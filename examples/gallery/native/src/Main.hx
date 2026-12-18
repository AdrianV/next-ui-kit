import coconut.ui.Renderer;
import gallery.GalleryView;
import helder.app.ui.UiWindow;
import helder.engine.dom.Event;
import helder.engine.dom.MouseEvent;
import portable.Platform;

/**
 * Interactive native gallery: opens a real Helder window and mounts the shared
 * `GalleryView` into its document, then runs the app loop until the window closes.
 *
 * Run `--smoke` for a short self-closing check (used by the gallery gate when a
 * display is available): it verifies the window rendered the overview, clicks
 * the Data grid story and verifies the grids mounted before closing.
 */
class Main {
	static function main() {
		var smoke = Sys.args().indexOf("--smoke") >= 0;
		var window = UiWindow.open(null, {
			title: "next-ui gallery",
			width: 1280,
			height: 900
		});
		Renderer.mountInto(window.document.body, GalleryView.fromHxx({}, {height: "100vh"}));
		if (smoke) runSmoke(window);
		UiWindow.loop();
	}

	static function runSmoke(window:UiWindow) {
		var frames = 0;
		var clicked = false;
		var checks = 0;
		var vIdX = 0.0, vCustomerX = 0.0, vThIdX = 0.0, vThCustomerX = 0.0;
		var fIdX = 0.0, fCustomerX = 0.0, fHeadX = 0.0;
		function check(ok:Bool, message:String) {
			if (!ok) throw "GALLERY_INTERACTIVE_FAILED " + message;
			checks++;
		}
		window.onFrame = () -> {
			frames++;
			Renderer.updateAll();
			if (clicked && frames < 23) window.page.requestFrame();
			if (frames == 2) {
				check(window.document.getElementById("gallery-title") != null, "gallery title");
				check(window.document.getElementById("gallery-shell") != null, "gallery shell");
				check(window.document.getElementById("overview-welcome") != null, "overview story");
				var item = window.document.getElementById("story-data");
				check(item != null, "data story item");
				item.dispatchEvent(new MouseEvent("click", {bubbles: true, cancelable: true}));
				clicked = true;
				window.page.requestFrame();
			} else if (frames == 4 && clicked) {
				check(window.document.getElementById("grid-card") != null, "data story mounted");
				check(window.document.getElementById("orders-grid") != null, "orders grid mounted");
				check(window.document.getElementById("big-grid") != null, "big grid mounted");
				check(window.document.getElementById("virtual-grid") != null, "virtual grid mounted");
				check(window.document.getElementById("fixed-grid") != null, "fixed grid mounted");
				Platform.scrollIntoView(window.document.getElementById("virtual-grid"));
			} else if (frames == 7 && clicked) {
				var wrap = window.document.getElementById("virtual-grid-wrap");
				check(wrap != null, "virtual grid scroller mounted");
				if (wrap != null) {
					Platform.setScrollTop(wrap, 36.0 * 1000);
					wrap.dispatchEvent(new Event("scroll", {bubbles: false}));
				}
			} else if (frames == 13 && clicked) {
				var wrap = window.document.getElementById("virtual-grid-wrap");
				var cell = window.document.getElementById("virtual-grid-cell-V-01000-id");
				var customer = window.document.getElementById("virtual-grid-cell-V-01000-customer");
				var head = window.document.getElementById("virtual-grid-th-id");
				var headCustomer = window.document.getElementById("virtual-grid-th-customer");
				check(cell != null, "virtual scroll window moved");
				var wrapRect = Platform.rect(wrap);
				var headRect = Platform.rect(head);
				check(wrapRect != null && headRect != null && Math.abs(headRect.y - wrapRect.y) <= 4, 'virtual header stayed pinned in the window: wrap=$wrapRect head=$headRect');
				var cellRect = Platform.rect(cell), customerRect = Platform.rect(customer), headCustomerRect = Platform.rect(headCustomer);
				check(cellRect != null && customerRect != null && headRect != null && headCustomerRect != null, "virtual frozen geometry available");
				if (cellRect != null) vIdX = cellRect.x;
				if (customerRect != null) vCustomerX = customerRect.x;
				if (headRect != null) vThIdX = headRect.x;
				if (headCustomerRect != null) vThCustomerX = headCustomerRect.x;
				Platform.setScrollLeft(wrap, 80);
				wrap.dispatchEvent(new Event("scroll", {bubbles: false}));
			} else if (frames == 16 && clicked) {
				var wrap = window.document.getElementById("virtual-grid-wrap");
				var cell = window.document.getElementById("virtual-grid-cell-V-01000-id");
				var customer = window.document.getElementById("virtual-grid-cell-V-01000-customer");
				var head = window.document.getElementById("virtual-grid-th-id");
				var headCustomer = window.document.getElementById("virtual-grid-th-customer");
				var cellRect = Platform.rect(cell), customerRect = Platform.rect(customer), headRect = Platform.rect(head), headCustomerRect = Platform.rect(headCustomer);
				check(Platform.scrollLeft(wrap) > 40 && cellRect != null && customerRect != null && Math.abs(cellRect.x - vIdX) <= 4 && Math.abs(customerRect.x - vCustomerX) <= 4, 'virtual frozen cells stayed pinned horizontally in the window: left=${Platform.scrollLeft(wrap)} expected=$vIdX/$vCustomerX now=$cellRect/$customerRect');
				check(headRect != null && headCustomerRect != null && Math.abs(headRect.x - vThIdX) <= 4 && Math.abs(headCustomerRect.x - vThCustomerX) <= 4, 'virtual frozen headers stayed pinned horizontally in the window: expected=$vThIdX/$vThCustomerX now=$headRect/$headCustomerRect');
				Platform.scrollIntoView(window.document.getElementById("fixed-grid"));
			} else if (frames == 19 && clicked) {
				var wrap = window.document.getElementById("fixed-grid-wrap");
				check(wrap != null, "fixed grid scroller mounted");
				var cellRect = Platform.rect(window.document.getElementById("fixed-grid-cell-F-001-id"));
				var customerRect = Platform.rect(window.document.getElementById("fixed-grid-cell-F-001-customer"));
				var headRect = Platform.rect(window.document.getElementById("fixed-grid-th-customer"));
				check(cellRect != null && customerRect != null && headRect != null, "fixed frozen geometry available");
				if (cellRect != null) fIdX = cellRect.x;
				if (customerRect != null) fCustomerX = customerRect.x;
				if (headRect != null) fHeadX = headRect.x;
				if (wrap != null) {
					Platform.setScrollLeft(wrap, 200);
					wrap.dispatchEvent(new Event("scroll", {bubbles: false}));
				}
			} else if (frames == 22 && clicked) {
				var wrap = window.document.getElementById("fixed-grid-wrap");
				var cellRect = Platform.rect(window.document.getElementById("fixed-grid-cell-F-001-id"));
				var customerRect = Platform.rect(window.document.getElementById("fixed-grid-cell-F-001-customer"));
				var headRect = Platform.rect(window.document.getElementById("fixed-grid-th-customer"));
				check(Platform.scrollLeft(wrap) > 150 && cellRect != null && customerRect != null && Math.abs(cellRect.x - fIdX) <= 4 && Math.abs(customerRect.x - fCustomerX) <= 4, 'fixed frozen cells stayed pinned horizontally in the window: left=${Platform.scrollLeft(wrap)} expected=$fIdX/$fCustomerX now=$cellRect/$customerRect');
				check(headRect != null && Math.abs(headRect.x - fHeadX) <= 4, 'fixed frozen header stayed pinned horizontally in the window: expected=$fHeadX now=$headRect');
				Sys.println('GALLERY_INTERACTIVE_OK checks=$checks frames=$frames');
				window.close();
			} else if (frames > 200) {
				throw "GALLERY_INTERACTIVE_FAILED timeout waiting for interaction";
			}
		};
	}
}
