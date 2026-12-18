package gallery;

import coconut.ui.View;
import nextui.Direction;
import nextui.IconName;
import nextui.Size;
import nextui.Space;
import nextui.Tone;
import nextui.Variant;
import nextui.feedback.Alert;
import nextui.feedback.Badge;
import nextui.feedback.EmptyState;
import nextui.feedback.Progress;
import nextui.feedback.Skeleton;
import nextui.feedback.Spinner;
import nextui.nav.Toolbar;
import nextui.nav.ToolbarItem;
import nextui.nav.ToolbarItemKind;
import nextui.overlays.Modal;
import nextui.overlays.OverlayController;
import nextui.primitives.Button;
import nextui.primitives.Card;
import nextui.primitives.Heading;
import nextui.primitives.Stack;
import nextui.primitives.Text;

/** Gallery overview story: primitives, feedback, toolbar and overlay demos. */
class OverviewView extends View {
	@:skipCheck @:attribute var overlays:OverlayController;

	@:state var modalOpen:Bool = false;
	@:state var favorite:Bool = true;
	@:state var count:Int = 0;
	@:state var lastAction:String = "idle";

	function openConfirm() {
		overlays.confirm({
			title: "Publish changes?",
			message: "This is a gallery overlay demo.",
			confirmLabel: "Publish",
			cancelLabel: "Cancel"
		}).handle(outcome -> switch outcome {
			case Success(value): lastAction = value ? "confirmed" : "cancelled";
			case Failure(_): lastAction = "dismissed";
		});
	}

	function openToast() {
		overlays.toast("Gallery toast", {tone: Tone.Success, duration: 0});
		lastAction = "toast";
	}

	function toolbarItems():Array<ToolbarItem>
		return [
			new ToolbarItem("gallery-confirm", "Confirm", ToolbarItemKind.Button, Info),
			new ToolbarItem("gallery-toast", "Toast", ToolbarItemKind.Button, Check),
			new ToolbarItem("gallery-modal", "Modal", ToolbarItemKind.Button, Menu),
			ToolbarItem.separator(),
			new ToolbarItem("gallery-favorite", "Favorite", ToolbarItemKind.Toggle, null, false, favorite),
			ToolbarItem.spacer(),
			new ToolbarItem("gallery-reset", "Reset", ToolbarItemKind.Button, Close)
		];

	function toolbarAction(item:ToolbarItem) {
		switch item.id {
			case "gallery-confirm": openConfirm();
			case "gallery-toast": openToast();
			case "gallery-modal":
				modalOpen = true;
				lastAction = "modal";
			case "gallery-favorite":
				favorite = !favorite;
				lastAction = favorite ? "favorited" : "unfavorited";
			case "gallery-reset":
				count = 0;
				favorite = true;
				lastAction = "reset";
			default:
		}
	}

	function closeModal() {
		modalOpen = false;
		lastAction = "modal-closed";
	}

	function render()
		<Stack id="overview-stack" direction={Column} gap={Space.Lg}>
			<Card id="overview-welcome">
				<header>
					<Stack direction={Row} gap={Sm} align={Center}>
						<Heading id="overview-title" level={H2}>Build business UIs once</Heading>
						<Badge id="overview-version" tone={Tone.Accent}>0.1</Badge>
					</Stack>
				</header>
				<body>
					<Stack direction={Column} gap={Md}>
						<Text>One portable component source for native Helder and browser DOM: forms, validation, overlays, layout, navigation and data grids.</Text>
						<Stack direction={Row} gap={Sm} align={Center} wrap={true}>
							<Button id="overview-increment" onPress={() -> { count++; lastAction = "increment"; }}>{"Clicked " + count}</Button>
							<Button id="overview-secondary" variant={Variant.Secondary}>Secondary</Button>
							<Button id="overview-outline" variant={Variant.Outline}>Outline</Button>
							<Button id="overview-danger" variant={Variant.Danger}>Danger</Button>
							<Button id="overview-disabled" disabled={true}>Disabled</Button>
						</Stack>
						<Text id="overview-mirror">{"Last action: " + lastAction}</Text>
					</Stack>
				</body>
			</Card>
			<Card id="overview-toolbar-card">
				<header><Heading level={H3}>Toolbar and overlays</Heading></header>
				<body>
					<Stack direction={Column} gap={Md}>
						<Toolbar id="gallery-toolbar" items={toolbarItems()} onAction={toolbarAction} overflowBelow={360.0} ariaLabel="Gallery actions" />
						<Text id="overview-toolbar-mirror">{"Overlay action: " + lastAction}</Text>
					</Stack>
				</body>
			</Card>
			<Card id="overview-feedback-card">
				<header><Heading level={H3}>Feedback</Heading></header>
				<body>
					<Stack direction={Column} gap={Md}>
						<Stack direction={Row} gap={Sm} align={Center} wrap={true}>
							<Badge id="overview-badge-success" tone={Tone.Success}>Paid</Badge>
							<Badge tone={Tone.Warning}>Open</Badge>
							<Badge tone={Tone.Danger}>Overdue</Badge>
							<Spinner label="Loading gallery" />
							<Skeleton width="120px" height="16px" />
						</Stack>
						<Alert id="overview-alert" tone={Tone.Success} title="Saved">Your changes are in sync.</Alert>
						<Progress id="overview-progress" value={0.65} />
						<EmptyState id="overview-empty" title="Nothing here yet" description="Create your first story to populate the gallery." />
					</Stack>
				</body>
			</Card>
			<Modal id="gallery-modal-dialog" open={modalOpen} title="Gallery modal" onClose={closeModal} size={Size.Md}>
				<body><Text id="gallery-modal-text">Modal dialogs trap focus, close on Escape/back/backdrop and restore focus.</Text></body>
				<footer>
					<Button id="gallery-modal-close" onPress={closeModal}>Close</Button>
				</footer>
			</Modal>
		</Stack>;
}
