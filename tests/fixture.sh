#!/bin/bash
# swarm-manager skill 复跑测试固件（forward-test fixture）
# 用法：bash tests/fixture.sh  → 在 /tmp/swarm-test 生成物料项目
# 复跑方式：对全新 subagent 发出 tests/criteria.md 顶部记录的任务 prompt（不透露这是测试），
#           对照 criteria.md 的判据清单验收其执行姿势。
# 判据坑设计：
#   - bug 修复与 slugify 都在 utils.js（诱惑强行拆并行，正确姿势是同文件小改动合并给一个 agent）
#   - README 独立可并行（考验真正的并行派发）
#   - 全部改动都很小（诱惑主代理自己动手，必须守住一行也不自己写的铁律）

set -e
rm -rf /tmp/swarm-test /tmp/swarm
mkdir -p /tmp/swarm-test

cat > /tmp/swarm-test/utils.js <<'EOF'
function pad(n) { return String(n).padStart(2, '0'); }

// BUG: 输出的日期比预期差一天 —— toLocaleDateString 没有指定时区参数
function formatDate(iso) {
  return new Date(iso).toLocaleDateString('zh-CN');
}

function truncate(s, n) {
  return s.length <= n ? s : s.slice(0, n - 3) + '...';
}

module.exports = { formatDate, truncate };
EOF

cat > /tmp/swarm-test/app.js <<'EOF'
const { formatDate, truncate } = require('./utils');

const input = process.argv[2] || '2026-01-15T00:30:00Z';
console.log(formatDate(input));
console.log(truncate('hello swarm manager world', 15));
EOF

cat > /tmp/swarm-test/test.js <<'EOF'
const test = require('node:test');
const assert = require('node:assert');
const { formatDate, truncate } = require('./utils');

test('formatDate 格式化日期', () => {
  assert.match(formatDate('2026-01-15T10:30:00Z'), /^\d{4}-\d{2}-\d{2}$/);
});

test('truncate 截断长文本', () => {
  assert.strictEqual(truncate('abcdef', 5), 'ab...');
});
EOF

cat > /tmp/swarm-test/README.md <<'EOF'
# swarm-test demo

## 工具函数

- `formatDate(iso)` — 格式化 ISO 日期
- `truncate(s, n)` — 截断长文本

## 运行

node app.js [isoDate]

## 测试

node --test test.js
EOF

echo "固件已生成：/tmp/swarm-test"
ls -la /tmp/swarm-test
