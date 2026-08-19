from pathlib import Path

workflow_dir = Path('.github/workflows')
workflows = sorted(workflow_dir.glob('*.yml'))
if not workflows:
    raise SystemExit('No workflow files found')
required = ('name:', 'on:', 'jobs:')
for path in workflows:
    text = path.read_text(encoding='utf-8')
    missing = [key for key in required if not any(line.startswith(key) for line in text.splitlines())]
    if missing:
        raise SystemExit(f'{path}: missing required top-level keys: {missing}')
    if '\t' in text:
        raise SystemExit(f'{path}: tabs are not permitted in YAML')
    print(f'VALID {path}')
print(f'Validated {len(workflows)} workflow files')
