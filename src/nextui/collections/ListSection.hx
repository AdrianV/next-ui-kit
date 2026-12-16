package nextui.collections;

/** A labelled section of a List/VirtualList (for grouped/media/contact lists). */
class ListSection<T> {
	public var id:String;
	public var label:String;
	public var items:Array<T>;

	public function new(id:String, label:String, items:Array<T>) {
		this.id = id;
		this.label = label;
		this.items = items;
	}
}
