package nextui.css;

#if macro
import haxe.macro.Context;
import haxe.macro.Expr;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;
import helder.core.css.Css;
import helder.core.css.CssDeclaration;
import helder.core.css.CssRule;
import helder.engine.css.CssDiagnostic;
import helder.engine.css.CssScope;
using StringTools;

typedef JsModule = {
	file:String,
	type:String,
	css:String,
	deps:Array<String>
}
#end

/**
	Typed CSS modules and global sheets for next-ui.

	`UiCss.load(path)` returns scoped class names typed from the file: a
	`.card-title` rule becomes the field `cardTitle`, so a misspelt name is a
	compile error.

	The same `CssScope` compilation runs on both targets; only registration
	differs:

	- native (`target.name == "hxmc"`): the module is delegated to Helder's
	  `CssModule` (scoped, compiled, registered at build time, with Helder's
	  development swaps);
	- browser (`target.name == "js"`): the names are generated as a Haxe
	  type and one deterministic stylesheet is written after typing to
	  `-D nextui.css.out` (default `nextui.css` in the working directory).
	  There is no runtime stylesheet injection.

	`UiCss.include(path)` installs a global sheet such as `tokens.css` or
	`base.css`. `load` makes sure the kit's own tokens and base sheets are
	registered first, so components work without a separate setup call.

	Class names are hashed from the file's path relative to the project root:
	`-D nextui.css.root=<path>` for the browser lane, and Helder's
	`-D helder.root=<path>` for the native lane. Giving both lanes the same
	root makes the scoped names identical across backends.
**/
class UiCss {
	public static macro function load(path:haxe.macro.Expr.ExprOf<String>):haxe.macro.Expr {
		var p = stringLiteral(path, "UiCss.load");
		var pos = path.pos;
		var file = resolve(p, pos);
		var target = Context.definedValue("target.name");
		switch target {
			case "hxmc":
				var calls = [for (defaultFile in defaultFiles(pos)) installCall(defineFile(defaultFile, pos), pos)];
				calls.push(loadCall(defineFile(file, pos), pos));
				return {expr: EBlock(calls), pos: pos};
			case "js":
				ensureDefaults();
				return loadCall(javascriptModule(file, pos), pos);
			default:
				Context.error('nextui.css: unsupported target "$target"', pos);
				return null;
		}
	}

	public static macro function include(path:haxe.macro.Expr.ExprOf<String>):haxe.macro.Expr {
		var p = stringLiteral(path, "UiCss.include");
		var pos = path.pos;
		var file = resolve(p, pos);
		var target = Context.definedValue("target.name");
		switch target {
			case "hxmc":
				return installCall(defineFile(file, pos), pos);
			case "js":
				javascriptInclude(file);
				return macro {};
			default:
				Context.error('nextui.css: unsupported target "$target"', pos);
				return null;
		}
	}

	#if macro
	static inline var CSS_DIR = "nextui/css/";
	static final DEFAULTS = ["tokens.css", "base.css"];

	// (browser lane: accumulated sheets and generated names types)
	private static final jsIncludes = new Map<String, String>();
	private static final jsIncludeOrder:Array<String> = [];
	private static final jsModules = new Map<String, JsModule>();
	private static final jsDefined = new Map<String, Bool>();
	private static var jsScheduled = false;

	static function stringLiteral(e:Expr, fn:String):String
		return switch e.expr {
			case EConst(CString(s, _)): s;
			case _:
				Context.error('$fn: a string literal', e.pos);
				null;
		}

	// (beside the calling module, then on the class path, then in the kit's css folder)
	static function resolve(path:String, pos:Position):String {
		if (path == null || path == "") {
			Context.error("nextui.css: empty path", pos);
			return null;
		}
		if (Path.isAbsolute(path)) {
			if (FileSystem.exists(path)) return FileSystem.fullPath(path);
			Context.error('nextui.css: no such file "$path"', pos);
			return null;
		}
		var dir = Path.directory(Context.getPosInfos(pos).file);
		if (dir != null && dir != "") {
			var beside = Path.join([dir, path]);
			if (FileSystem.exists(beside)) return FileSystem.fullPath(beside);
		}
		for (candidate in [path, CSS_DIR + path]) {
			var found = try Context.resolvePath(candidate) catch (_:Dynamic) null;
			if (found != null && FileSystem.exists(found)) return FileSystem.fullPath(found);
		}
		Context.error('nextui.css: no such file "$path" (looked beside the calling module, on the class path and in $CSS_DIR)', pos);
		return null;
	}

	static function defaultFiles(pos:Position):Array<String> {
		var files = [];
		for (name in DEFAULTS) {
			var found = try Context.resolvePath(CSS_DIR + name) catch (_:Dynamic) null;
			if (found == null || !FileSystem.exists(found)) {
				Context.error('nextui.css: missing kit stylesheet $CSS_DIR$name (is next-ui-kit/src on the class path?)', pos);
				continue;
			}
			files.push(FileSystem.fullPath(found));
		}
		return files;
	}

	static function cssRoot():String {
		var root = Context.definedValue("nextui.css.root");
		if (root == null || root == "") root = Sys.getCwd();
		return try FileSystem.fullPath(root) catch (_:Dynamic) root;
	}

	static function defineFile(file:String, pos:Position):String
		return helder.engine.css.CssModule.define(file, pos);

	static function methodCall(typeName:String, method:String, pos:Position):Expr
		return macro @:pos(pos) $p{typeName.split(".").concat([method])}();

	static function loadCall(typeName:String, pos:Position):Expr
		return methodCall(typeName, "load", pos);

	static function installCall(typeName:String, pos:Position):Expr
		return methodCall(typeName, "install", pos);

	// ---- browser lane -------------------------------------------------------

	static function ensureDefaults():Void {
		for (name in DEFAULTS) {
			var found = try Context.resolvePath(CSS_DIR + name) catch (_:Dynamic) null;
			if (found == null || !FileSystem.exists(found)) {
				Context.error('nextui.css: missing kit stylesheet $CSS_DIR$name (is next-ui-kit/src on the class path?)', Context.currentPos());
			} else {
				javascriptInclude(FileSystem.fullPath(found));
			}
		}
	}

	static function javascriptInclude(file:String):Void {
		if (jsIncludes.exists(file)) return;
		var text = File.getContent(file).split("\r\n").join("\n");
		jsIncludes.set(file, text);
		jsIncludeOrder.push(file);
		Context.registerModuleDependency(Context.getLocalModule(), file);
	}

	static function javascriptModule(file:String, pos:Position):String {
		var m = CssScope.compile(FileSystem.fullPath(file), {root: cssRoot(), support: true});
		report(m, pos);
		return javascriptType(m, pos);
	}

	static function javascriptType(m:CssScoped, pos:Position):String {
		var known = jsModules.get(m.file);
		if (known != null) return known.type;

		var deps = [for (d in m.composes) javascriptType(d, pos)];
		Context.registerModuleDependency(Context.getLocalModule(), m.file);

		var ownCss = [for (r in m.rules) rule(r)].join("");
		var fields = [];
		var values = [];
		var seen = new Map<String, String>();
		for (n in m.names) {
			var f = fieldName(n.name);
			if (f == null) {
				Context.error('nextui.css: .${n.name} (${Path.withoutDirectory(m.file)}) is not a Haxe field name', pos);
				continue;
			}
			if (seen.exists(f)) {
				Context.error('nextui.css: .${n.name} and .${seen.get(f)} (${Path.withoutDirectory(m.file)}) are both $f', pos);
				continue;
			}
			seen.set(f, n.name);
			fields.push({name: f, access: [AFinal], kind: FVar(macro :String), pos: pos});
			values.push({field: f, expr: macro $v{n.value}});
		}

		var namesType:ComplexType = TAnonymous(fields);
		var hash = haxe.crypto.Md5.encode(CssScope.signature(m) + "|" + ownCss + "|" + deps.join(",")).substr(0, 8);
		var className = "Css_" + ~/[^A-Za-z0-9_]/g.replace(m.key, "_") + "_" + hash;
		var typeName = "nextui.css.generated." + className;

		var already = try Context.getType(typeName) catch (_:Dynamic) null;
		if (already == null && !jsDefined.exists(typeName)) {
			jsDefined.set(typeName, true);
			var namesExpr:Expr = {expr: EObjectDecl(values), pos: pos};
			var def:TypeDefinition = {
				pack: ["nextui", "css", "generated"],
				name: className,
				pos: pos,
				fields: [
					{
						name: "names",
						access: [AStatic, APublic, AFinal],
						pos: pos,
						kind: FVar(namesType, namesExpr)
					},
					{
						name: "load",
						access: [AStatic, APublic],
						pos: pos,
						kind: FFun({
							args: [],
							ret: namesType,
							expr: macro return names,
							params: []
						})
					}
				],
				meta: [{name: ":keep", params: [], pos: pos}],
				kind: TDClass(),
				params: [],
				isExtern: false
			};
			Context.defineType(def);
		}

		jsModules.set(m.file, {file: m.file, type: typeName, css: ownCss, deps: deps});
		scheduleCssWrite();
		return typeName;
	}

	static function report(m:CssScoped, pos:Position):Void {
		for (d in m.diagnostics) {
			var where = '${relativePath(d.file)}:${d.line}:${d.column}';
			if ((d.severity : String) == "error") Context.error('$where: ${d.message}', pos)
			else Context.warning('$where: ${d.message}', pos);
		}
	}

	static function relativePath(file:String):String {
		var root = cssRoot();
		var full = file.split("\\").join("/");
		return if (full.startsWith(root + "/")) full.substr(root.length + 1) else Path.withoutDirectory(full);
	}

	static function fieldName(name:String):Null<String> {
		var parts = name.split("-"), out = parts[0];
		for (p in parts.slice(1)) out += p.length == 0 ? "_" : p.charAt(0).toUpperCase() + p.substr(1);
		return ~/^[A-Za-z_][A-Za-z0-9_]*$/.match(out) && !KEYWORDS.contains(out) ? out : null;
	}

	static final KEYWORDS = ("abstract break case cast catch class continue default do dynamic else enum extends extern false final for"
		+ " function if implements import in inline interface macro new null operator overload override package private public return"
		+ " static switch this throw true try typedef untyped using var while").split(" ");

	static function scheduleCssWrite():Void {
		if (jsScheduled) return;
		jsScheduled = true;
		Context.onAfterTyping(_ -> writeCss());
	}

	static function writeCss():Void {
		var chunks:Array<String> = [];
		for (file in jsIncludeOrder) {
			var text = jsIncludes.get(file);
			if (text != null && text != "") chunks.push(trimEnd(text));
		}

		var seen = new Map<String, Bool>();
		function visit(file:String) {
			if (seen.exists(file)) return;
			seen.set(file, true);
			var m = jsModules.get(file);
			if (m == null) return;
			for (dep in m.deps) visit(dep);
			if (m.css != "") chunks.push(m.css);
		}

		var files = [for (file in jsModules.keys()) file];
		files.sort(Reflect.compare);
		for (file in files) visit(file);

		var css = chunks.length == 0 ? "" : chunks.join("\n") + "\n";
		var configured = Context.definedValue("nextui.css.out");
		var out = configured == null || configured == "" ? "nextui.css" : configured;
		var full = Path.isAbsolute(out) ? out : Path.join([Sys.getCwd(), out]);
		var dir = Path.directory(full);
		if (dir != "" && !FileSystem.exists(dir)) FileSystem.createDirectory(dir);
		var temp = '$full.tmp';
		File.saveContent(temp, css);
		// (rename replaces atomically on POSIX; Windows needs the old file gone first)
		try FileSystem.rename(temp, full) catch (_:Dynamic) {
			if (FileSystem.exists(full)) FileSystem.deleteFile(full);
			FileSystem.rename(temp, full);
		}
	}

	static function trimEnd(s:String):String {
		var n = s.length;
		while (n > 0) {
			var c = StringTools.fastCodeAt(s, n - 1);
			if (c != " ".code && c != "\t".code && c != "\n".code && c != "\r".code) break;
			n--;
		}
		return s.substr(0, n);
	}

	static function rule(r:CssRule):String
		return switch r {
			case Qualified(prelude, ds, rules):
				Css.serialize(prelude) + "{" + declarations(ds) + [for (r in rules) rule(r)].join("") + "}";
			case At(name, prelude, null):
				'@$name${Css.serialize(prelude)};';
			case At(name, prelude, block):
				'@$name${Css.serialize(prelude)}{' + [for (r in block) rule(r)].join("") + "}";
			case Declarations(ds):
				declarations(ds);
		}

	static function declarations(ds:Array<CssDeclaration>):String
		return [for (d in ds) d.name + ":" + Css.serialize(d.value) + (d.important ? "!important" : "") + ";"].join("");
	#end
}
