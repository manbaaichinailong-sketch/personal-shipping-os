"""Offline SQL regression: run with Python 3; optional argv[1] = source root."""
import json
import re
import sqlite3
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(sys.argv.pop(1)) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1]


class CycleGuards(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(":memory:")
        self.db.row_factory = sqlite3.Row
        source = (ROOT / "segment_cycle_engine_v011_patch.sql").read_text()
        schema = re.search(r"CREATE TABLE segment_cycle_inputs_v01 \(.*?\n\);", source, re.S).group()
        self.db.executescript(schema)
        self.sql = (ROOT / "segment_cycle_engine_v02.sql").read_text()
        self.db.executescript(self.sql)

    def tearDown(self):
        self.db.close()

    def state(self, **changes):
        data = dict(segment="dry_bulk", orderbook_ratio=11, orderbook_qualifier="=",
                    orderbook_basis="vessel-count basis", fleet_growth=2.5,
                    demand_low=3, demand_high=4, effective_supply_low=1, effective_supply_high=2)
        data.update(changes)
        self.db.execute("DELETE FROM segment_cycle_inputs_v01")
        self.db.execute(f"INSERT INTO segment_cycle_inputs_v01 ({','.join(data)}) VALUES ({','.join('?' for _ in data)})", list(data.values()))
        return dict(self.db.execute("SELECT * FROM v_segment_cycle_summary_v02").fetchone())

    def test_envelope(self):
        for low, high, expected in [(1, 5, "MIXED"), (2.5, 4, "TIGHTENING"),
                                    (0, 1.5, "LOOSENING"), (1.6, 2.4, "BALANCED"),
                                    (1.5, 2.5, "MIXED")]:
            row = self.state(demand_low=low, demand_high=high, effective_supply_low=2)
            self.assertEqual((row["gap_low_pp"], row["gap_high_pp"]), (round(low-2,8), round(high-2,8)))
            self.assertEqual(row["cycle_position"], expected)
            if expected == "MIXED":
                self.assertEqual(row["confidence"], "LOW")

    def test_snapshot(self):
        for date, status in [("2000-01-01", "STALE"), ("2999-01-01", "FUTURE"), (None, "INVALID")]:
            row = self.state(refreshed_at=date)
            self.assertEqual((row["cycle_position"], row["confidence"], row["evidence_gate"]),
                             ("UNKNOWN", "LOW", "FAIL_SNAPSHOT_"+status))

    def test_type_and_basis(self):
        for change in [dict(orderbook_basis="TEU capacity basis"), dict(orderbook_basis=None),
                       dict(demand_high="bad"), dict(fleet_growth="n/a"), dict(orderbook_ratio="bad")]:
            self.assertEqual(self.state(**change)["cycle_position"], "UNKNOWN")

    def test_container_snapshot_does_not_raise_confidence(self):
        row = self.state(segment="container", orderbook_basis="TEU capacity basis",
                         observed_demand_growth=5, route_normalization_impact=-1, freight_snapshot=1300)
        self.assertEqual((row["cycle_position"], row["confidence"]), ("TIGHTENING", "MEDIUM"))

    def test_valid_scenario(self):
        row = self.state()
        self.assertEqual((row["cycle_position"], row["confidence"]), ("TIGHTENING", "MEDIUM"))

    def test_reversed_ranges_fail_closed(self):
        for changes in [dict(demand_low=4, demand_high=3), dict(effective_supply_low=2, effective_supply_high=1)]:
            with self.subTest(changes=changes):
                row = self.state(**changes)
                self.assertEqual(row["cycle_position"], "UNKNOWN")
                self.assertEqual(row["evidence_gate"], "FAIL_CORE_BLOCKS")
                self.assertIsNone(row["demand_effective_supply_gap_pp"])
                self.assertEqual(row["available_block_count"], 2)

    def test_orderbook_bounds(self):
        cases = [(11, ">", 2.5, "UNKNOWN"), (12, "<", 2.5, "DISCIPLINED"),
                 (18, ">", 2.5, "EXPANDING"), (18, ">=", 2.5, "UNKNOWN"),
                 (18, "<=", 3.5, "MODERATE"), (11, "approx", 2.5, "UNKNOWN"),
                 (11, None, 2.5, "UNKNOWN"), (-1, "=", 2.5, "UNKNOWN")]
        for value, qualifier, fleet, expected in cases:
            with self.subTest(value=value, qualifier=qualifier, fleet=fleet):
                row = self.state(orderbook_ratio=value, orderbook_qualifier=qualifier, fleet_growth=fleet)
                self.assertEqual(row["nominal_supply_state"], expected)
                if expected == "UNKNOWN":
                    self.assertEqual(row["cycle_position"], "UNKNOWN")

    def test_container_bounds(self):
        cases = [(30, "<", "UNKNOWN"), (30, ">", "HEAVY_PIPELINE"),
                 (20, "<", "MODERATE_PIPELINE"), (20, "<=", "UNKNOWN"),
                 (20, "=", "ELEVATED_PIPELINE"), (30, "=", "HEAVY_PIPELINE")]
        for value, qualifier, expected in cases:
            with self.subTest(value=value, qualifier=qualifier):
                row = self.state(segment="container", orderbook_basis="TEU capacity basis",
                                 orderbook_ratio=value, orderbook_qualifier=qualifier,
                                 observed_demand_growth=5, route_normalization_impact=-10)
                self.assertEqual(row["nominal_supply_state"], expected)

    def test_missing_and_other_segment(self):
        for changes in [dict(demand_low=None), dict(segment="tanker", subsegment="crude_tanker")]:
            self.assertEqual(self.state(**changes)["cycle_position"], "UNKNOWN")

    def test_view_reinstall_preserves_inputs(self):
        before = self.state()
        self.db.executescript(self.sql)
        after = dict(self.db.execute("SELECT * FROM v_segment_cycle_summary_v02").fetchone())
        self.assertEqual(before, after)

    def test_cycle_to_roles_and_personal_fit_isolation(self):
        valid = self.state()
        invalid = self.state(demand_low=4, demand_high=3)
        module_url = (ROOT / "src/role_generator_v02.ts").resolve().as_uri()
        script = """
import { readFileSync } from 'node:fs';
const { generateRoleCandidates } = await import(MODULE_URL);
const [valid, invalid, stale, ambiguous] = JSON.parse(readFileSync(0, 'utf8'));
console.log(JSON.stringify({
  valid: generateRoleCandidates([valid]),
  invalid: generateRoleCandidates([invalid, stale, ambiguous]),
  highFit: generateRoleCandidates([{...valid, personal_fit_score:100}]),
  lowFit: generateRoleCandidates([{...valid, personal_fit_score:0}])
}));
""".replace("MODULE_URL", json.dumps(module_url))
        result = subprocess.run(["node", "--input-type=module", "-e", script],
                                input=json.dumps([valid, invalid, self.state(refreshed_at="2000-01-01"), self.state(demand_low=1, demand_high=6)]), text=True, capture_output=True, check=True)
        result = json.loads(result.stdout)
        self.assertEqual(len(result["valid"]), 4)
        self.assertEqual(result["invalid"], [])
        self.assertEqual(result["highFit"], result["lowFit"])


if __name__ == "__main__":
    unittest.main(verbosity=2)

