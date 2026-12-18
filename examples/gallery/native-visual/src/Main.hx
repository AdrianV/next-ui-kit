import coconut.ui.Renderer;
import gallery.GalleryView;
import helder.engine.ui.Page;
import helder.engine.ui.draw.soft.SoftCanvas;
import haxe.io.Bytes;

/** Native gallery visual capture (desktop, mobile, data and lookup stories). */
class Main {
	static var checks = 0;

	static function check(ok:Bool, message:String) {
		if (!ok) throw "GALLERY_NATIVE_FAILED " + message;
		checks++;
	}

	static function sync(page:Page) {
		for (i in 0...4) {
			Renderer.updateAll();
			page.update();
		}
	}

	static function capture(name:String, width:Int, height:Int, story:String) {
		var page = new Page(width, height);
		page.prefs = {pointer: "fine", anyPointer: "fine", hover: "hover", anyHover: "hover", reducedMotion: true, contrast: "no-preference", forcedColors: false, invertedColors: false};
		var started = haxe.Timer.stamp();
		var mounted = Renderer.mountOwned(page.document.body, GalleryView.fromHxx({}, {height: Std.string(height) + "px", initialStory: story}));
		sync(page);
		var doc = page.document;
		check(doc.getElementById("gallery-title") != null && doc.getElementById("gallery-title").textContent.indexOf("next-ui gallery") >= 0, "gallery title");
		var shell = doc.getElementById("gallery-shell");
		check(shell != null, "gallery shell");
		if (width < 720) {
			check(shell.getAttribute("data-narrow") == "true" && doc.getElementById("gallery-shell-sidebar") == null && doc.getElementById("gallery-shell-sidebar-toggle") != null, "gallery mobile shell");
		} else {
			check(shell.getAttribute("data-narrow") == "false" && doc.getElementById("gallery-shell-sidebar") != null, "gallery desktop shell");
		}
		if (story == "story-overview") {
			check(doc.getElementById("overview-welcome") != null && doc.getElementById("gallery-toolbar") != null, "gallery overview story");
		} else if (story == "story-data") {
			check(doc.getElementById("orders-grid") != null && doc.getElementById("big-grid") != null, "gallery data story");
		} else if (story == "story-lookup") {
			check(doc.getElementById("lookup-card") != null && doc.getElementById("lookup-grid") == null && doc.getElementById("vgrid") != null && doc.getElementById("vlist-variable") != null, "gallery lookup story");
		} else if (story == "story-lists") {
			check(doc.getElementById("list-card") != null && doc.getElementById("media-list") != null && doc.getElementById("grouped-list") != null && doc.getElementById("vlist-sections") != null && doc.getElementById("rail-list") != null && doc.getElementById("rail-list-index") != null, "gallery lists story");
		} else if (story == "story-mobile") {
			check(doc.getElementById("mobile-card") != null && doc.getElementById("smart-role") != null && doc.getElementById("mobile-segmented") != null && doc.getElementById("mobile-stepper") != null && doc.getElementById("chip-design") != null && doc.getElementById("demo-navbar") != null && doc.getElementById("demo-tabbar") != null && doc.getElementById("demo-ptr") != null && doc.getElementById("demo-timeline") != null, "gallery mobile controls story");
		}
		var canvas = new SoftCanvas();
		var pixels = Bytes.alloc(width * height * 4);
		canvas.begin(width, height, helder.core.Color.WHITE);
		page.paint(canvas);
		canvas.readPixels(pixels);
		var output = Sys.getEnv("NEXT_UI_OUT") ?? "bin";
		if (!sys.FileSystem.exists(output)) sys.FileSystem.createDirectory(output);
		sys.io.File.saveBytes(haxe.io.Path.join([output, name + ".rgba"]), pixels);
		sys.io.File.saveContent(haxe.io.Path.join([output, name + ".json"]), '{"width":$width,"height":$height}');
		mounted.dispose();
		var elapsed = (haxe.Timer.stamp() - started) * 1000;
		Sys.println('CAPTURE $name ${width}x$height ms=' + Math.round(elapsed));
	}

	static function main() {
		capture("native-desktop", 1280, 900, "story-overview");
		capture("native-mobile", 390, 844, "story-overview");
		capture("native-data", 1280, 900, "story-data");
		capture("native-lookup", 1280, 900, "story-lookup");
		capture("native-lists", 1280, 900, "story-lists");
		capture("native-controls", 1280, 900, "story-mobile");
		Sys.println('GALLERY_NATIVE_OK checks=$checks');
	}
}
