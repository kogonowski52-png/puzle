#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# Keep test progress isolated from the real player's save.
test_data=$(mktemp -d)
trap 'rm -rf "$test_data"' EXIT
XDG_DATA_HOME="$test_data" timeout 180s godot --headless --path . --script tests/run.gd
XDG_DATA_HOME="$test_data/billing" timeout 60s godot --headless --path . --script tests/billing.gd
XDG_DATA_HOME="$test_data/interaction" timeout 60s godot --headless --path . --script tests/interaction.gd
XDG_DATA_HOME="$test_data/v2" timeout 90s godot --headless --path . --script tests/v2.gd
XDG_DATA_HOME="$test_data/campaign" timeout 90s godot --headless --path . --script tests/campaign.gd
XDG_DATA_HOME="$test_data/campaign_ads" timeout 90s godot --headless --path . --script tests/campaign_ads.gd
XDG_DATA_HOME="$test_data/hammer_restart" timeout 90s godot --headless --path . --script tests/hammer_restart.gd
XDG_DATA_HOME="$test_data/monetization" timeout 120s godot --headless --path . --script tests/monetization.gd
XDG_DATA_HOME="$test_data/auto_retry" timeout 120s godot --headless --path . --script tests/auto_retry.gd
XDG_DATA_HOME="$test_data/tactics" timeout 120s godot --headless --path . --script tests/tactics.gd
XDG_DATA_HOME="$test_data/crystal" timeout 120s godot --headless --path . --script tests/crystal_features.gd
python3 -m unittest discover -s tests -p 'test_*.py'
