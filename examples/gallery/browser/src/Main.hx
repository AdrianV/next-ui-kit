import coconut.ui.Renderer;
import gallery.GalleryView;
import js.Browser;

class Main {
	static function main() {
		var doc = Browser.document;
		try {
			Renderer.mountInto(doc.body, GalleryView.fromHxx({}, {}));
			Renderer.updateAll();
			Renderer.updateAll();
			doc.documentElement.setAttribute("data-gallery", "ready");
		} catch (e:Dynamic) {
			doc.documentElement.setAttribute("data-gallery", "error");
			doc.documentElement.setAttribute("data-gallery-error", Std.string(e));
		}
	}
}
