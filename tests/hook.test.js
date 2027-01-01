const { describe, it } = require('node:test');
const assert = require('node:assert/strict');
const path = require('path');
const { spawnSync } = require('child_process');

const HOOKS = [
  path.join(__dirname, '..', 'adapters', 'hooks', 'pdlc-stage-gate.sh'),
  path.join(__dirname, '..', '.agentic-pdlc', 'hooks', 'pdlc-stage-gate.sh'),
];

function run(hook, command) {
  const input = JSON.stringify({ hook_event_name: 'PreToolUse', tool_name: 'Bash', tool_input: { command } });
  // Run outside any git repo so the branch lookup finds nothing.
  return spawnSync('bash', [hook], { input, encoding: 'utf8', cwd: require('os').tmpdir() });
}

for (const hook of HOOKS) {
  describe(`stage gate hook: ${path.relative(path.join(__dirname, '..'), hook)}`, () => {
    for (const cmd of [
      'gh issue edit 12 --add-label spec:approved',
      'gh issue edit 12 --add-label "risk:low"',
      'gh pr edit 3 --add-label human-approved',
      'gh issue edit 12 --remove-label risk:high',
      'gh api repos/o/r/issues/12/labels -f "labels[]=spec:approved"',
      'gh api -X DELETE repos/o/r/issues/12/labels/human-approved',
    ]) {
      it(`blocks: ${cmd}`, () => {
        const r = run(hook, cmd);
        assert.equal(r.status, 2);
        assert.match(r.stderr, /PM only/);
      });
    }

    for (const cmd of [
      'gh issue edit 12 --add-label stage:brainstorming',
      'gh issue view 12 --json labels --jq \'.labels[] | select(.name=="spec:approved")\'',
      'npm test',
    ]) {
      it(`allows: ${cmd}`, () => {
        assert.equal(run(hook, cmd).status, 0);
      });
    }

    it('blocks gh pr create when the issue cannot be determined', () => {
      const r = run(hook, 'gh pr create --title x');
      assert.equal(r.status, 2);
      assert.ok(r.stderr.length > 0);
    });
  });
}
