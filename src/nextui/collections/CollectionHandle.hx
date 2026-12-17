package nextui.collections;

/**
 Imperative navigation contract exposed by collection components (List,
 VirtualList, VirtualGrid). A focus owner such as ComboBox uses it to move
 the active item and activate it without moving DOM focus into the panel.
 When the collection itself has focus it handles the same keys internally.
**/
class CollectionHandle {
	public var scrollToIndex:Int->Void = _ -> {};
	public var scrollToKey:String->Void = _ -> {};
	/** Move the active item by a number of items; returns true when handled. */
	public var moveActive:Int->Bool = _ -> false;
	/** Move the active item by one viewport (keeping one overlap item); returns true when handled. */
	public var moveActivePage:Int->Bool = _ -> false;
	/** Move the active item to the first (true) or last (false) item; returns true when handled. */
	public var moveActiveEdge:Bool->Bool = _ -> false;
	/** Activate the currently active item; returns true when handled. */
	public var activateActive:Void->Bool = () -> false;
	/** Element id of the active item (for aria-activedescendant), or null. */
	public var activeId:Void->Null<String> = () -> null;
	/** Move DOM focus into the collection. */
	public var focus:Void->Void = () -> {};
	/** Current selected keys (a copy), for app-mounted selection feedback/select-all controls. */
	public var selectedKeys:Void->Array<String> = () -> [];
	/** Select every currently visible/selectable key (union with existing selection). */
	public var selectAllVisible:Void->Void = () -> {};
	/** Deselect the currently visible keys only, keeping hidden selections. */
	public var clearVisibleSelection:Void->Void = () -> {};
	/** Clear the entire selection. */
	public var clearSelection:Void->Void = () -> {};

	public function new() {}
}
