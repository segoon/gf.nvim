const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');

function resolve({ filename, text, cursor, config }) {
  const local = createRequire(filename);
  let ts;
  try { ts = local('typescript'); } catch { return; }
  const source = ts.createSourceFile(filename, text, ts.ScriptTarget.Latest, true);
  const start = source.getPositionOfLineAndCharacter(cursor[0] - 1, 0);
  const offset = start + Buffer.from(text.slice(start)).subarray(0, cursor[1]).toString().length;
  function specifier(node) {
    if (offset < node.getStart(source) || offset >= node.end) return;
    if (ts.isStringLiteralLike(node)) {
      const parent = node.parent;
      if (parent.moduleSpecifier === node || ts.isExternalModuleReference(parent) ||
          (ts.isCallExpression(parent) && parent.expression.kind === ts.SyntaxKind.ImportKeyword &&
           parent.arguments[0] === node)) return node;
    }
    return ts.forEachChild(node, specifier);
  }
  const literal = specifier(source);
  if (!literal) return;
  const name = literal.text;
  const file = config ? path.resolve(path.dirname(filename), config)
                      : ts.findConfigFile(path.dirname(filename), ts.sys.fileExists);
  if (!file) return;
  const raw = ts.readConfigFile(file, ts.sys.readFile);
  if (raw.error) return;
  const { options } = ts.parseJsonConfigFileContent(raw.config, ts.sys, path.dirname(file), {}, file);
  const paths = options.paths || {};
  let match = Object.hasOwn(paths, name) ? name : undefined;
  let capture = '';
  if (!match) {
    let longest = -1;
    for (const pattern of Object.keys(paths)) {
      const parts = pattern.split('*');
      if (parts.length !== 2) continue;
      const [prefix, suffix] = parts;
      if (name.length >= prefix.length + suffix.length && name.startsWith(prefix) &&
          name.endsWith(suffix) && prefix.length > longest) {
        match = pattern;
        longest = prefix.length;
        capture = name.slice(prefix.length, name.length - suffix.length);
      }
    }
  }
  if (!match) return;
  source.impliedNodeFormat = ts.getImpliedNodeFormatForFile?.(filename, undefined, ts.sys, options);
  const mode = ts.getModeForUsageLocation?.(source, literal, options);
  const result = ts.resolveModuleName(name, filename, options, ts.sys, undefined, undefined,
    mode);
  if (result.resolvedModule) return { path: result.resolvedModule.resolvedFileName };
  const candidates = paths[match].map(p => path.resolve(options.baseUrl || options.pathsBasePath ||
    path.dirname(file), p.replace('*', () => capture)));
  return { missing: candidates.join(' or ') || name };
}
const result = resolve(JSON.parse(fs.readFileSync(0, 'utf8')));
if (result) process.stdout.write(JSON.stringify(result));
