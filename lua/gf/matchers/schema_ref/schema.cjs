const fs = require('node:fs');
const { fileURLToPath, pathToFileURL } = require('node:url');
const yaml = require('yaml');

function inspect({ filename, text, cursor, pointer, format }) {
  const json = format === 'json' || (!format && /\.json$/i.test(filename));
  if (json) JSON.parse(text);
  const doc = yaml.parseDocument(text, { schema: json ? 'json' : 'core', prettyErrors: false });
  if (doc.errors.length) return;
  const file = pathToFileURL(filename);
  let root = doc.contents;
  let fragment = pointer;
  if (cursor) {
    const lines = text.split('\n');
    const before = lines.slice(0, cursor[0] - 1);
    const offset = before.reduce((n, l) => n + l.length + 1, 0) +
      Buffer.from(lines[cursor[0] - 1]).subarray(0, cursor[1]).toString().length;
    function at(node, base, resource) {
      if (!node?.range || offset < node.range[0] || offset >= node.range[1]) return;
      if (yaml.isMap(node)) {
        const id = node.get('$id');
        if (typeof id === 'string') {
          base = new URL(id, base);
          resource = node;
        }
        for (const { key, value } of node.items) {
          if (key?.value === '$ref' && yaml.isScalar(value) && typeof value.value === 'string' &&
              offset >= value.range[0] && offset < value.range[1]) {
            const uri = new URL(value.value, base);
            if (uri.protocol !== 'file:' || uri.host || uri.search) return;
            const hash = decodeURIComponent(uri.hash.slice(1));
            if (hash && !hash.startsWith('/')) return;
            const target = fileURLToPath(uri);
            return { path: target, pointer: hash,
              root: base.protocol === 'file:' && !base.host && target === fileURLToPath(base)
                ? resource : target === filename ? doc.contents : undefined };
          }
          const found = at(value, base, resource);
          if (found) return found;
        }
      } else if (yaml.isSeq(node)) {
        for (const item of node.items) {
          const found = at(item, base, resource);
          if (found) return found;
        }
      }
    }
    const selected = at(root, file, root);
    if (!selected) return;
    if (!selected.root) return { path: selected.path, pointer: selected.pointer };
    root = selected.root;
    fragment = selected.pointer;
  }
  let node = root;
  if (fragment) {
    for (const part of fragment.slice(1).split('/')) {
      if (/~(?![01])/.test(part)) return { unresolved: fragment };
      const token = part.replace(/~1/g, '/').replace(/~0/g, '~');
      if (yaml.isMap(node)) node = node.items.find(p => yaml.isScalar(p.key) && String(p.key.value) === token)?.value;
      else if (yaml.isSeq(node) && /^(0|[1-9]\d*)$/.test(token)) node = node.items[Number(token)];
      else node = undefined;
      if (!node?.range) return { unresolved: fragment };
    }
  }
  const lines = text.slice(0, node?.range?.[0] || 0).split('\n');
  return { path: filename, position: [lines.length, Buffer.byteLength(lines.at(-1))] };
}
const result = inspect(JSON.parse(fs.readFileSync(0, 'utf8')));
if (result) process.stdout.write(JSON.stringify(result));
