"""Rewrites ffi.symbols in package.blood from the declarations in mac/cocoa.blood."""
import re

source = open("mac/cocoa.blood", encoding="utf-8").read()
symbols = []
for m in re.finditer(r'@objc(?:_class)?\("([^"]+)"\)|\) (?:-> [^=\n]+)?= "([^"]+)"', source):
    name = m.group(1) or m.group(2)
    if name not in symbols:
        symbols.append(name)
package = open("package.blood", encoding="utf-8").read()
start = package.index("symbols: [") + len("symbols: [\n")
end = package.index("        ]\n        macos")
listing = "".join(f'            "{s}",\n' for s in symbols)
open("package.blood", "w", encoding="utf-8").write(package[:start] + listing + package[end:])
