"""Export an unsigned package for Play's internal track, using demo ad units."""
import argparse
import json
from pathlib import Path
import subprocess

from build_v2 import TEST_IDS
from configure_billing import validate_key
from prepare_release import validate
from verify_production import inspect

ROOT = Path(__file__).resolve().parents[1]

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--publisher-config", required=True, type=Path)
    parser.add_argument("--bundletool", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    publisher = json.loads(args.publisher_config.read_text())
    errors = validate(publisher, require_families_review=False)
    if errors:
        raise SystemExit("; ".join(errors))
    validate_key(json.loads((ROOT / "assets/billing_config.json").read_text())["public_key_base64"])
    config = {**publisher, "mode": "internal_test", "admob": {
        **publisher["admob"], "rewarded_id": TEST_IDS["rewarded_id"],
        "interstitial_id": TEST_IDS["interstitial_id"]
    }}
    config_path = ROOT / "assets/app_config.json"
    initial = config_path.read_bytes()
    output = args.output.resolve()
    output.parent.mkdir(parents=True, exist_ok=True)
    if output.exists():
        raise SystemExit(f"Output already exists: {output}")
    try:
        config_path.write_text(json.dumps(config, indent=2, ensure_ascii=False) + "\n")
        subprocess.run(["godot", "--headless", "--path", str(ROOT), "--export-release",
                        "Android AAB unsigned", str(output)], check=True)
        report = inspect(output, config, args.bundletool, candidate=True, internal_test=True)
        output.with_suffix(".json").write_text(json.dumps(report, indent=2) + "\n")
    finally:
        config_path.write_bytes(initial)

if __name__ == "__main__":
    main()
