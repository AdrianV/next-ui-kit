package nextui.data;

import coconut.ui.RenderResult;
import nextui.Align;
import nextui.data.FilterOperator;

/** Typed column descriptor for DataTable/DataSource. */
class Column<T> {
	public var id:String;
	public var label:String;
	public var width:Float;
	public var minWidth:Float = 48;
	public var align:Align = Align.Start;
	public var accessor:T->Dynamic;
	public var formatter:Null<(Dynamic,T)->String> = null;
	public var renderer:Null<(Dynamic,T)->RenderResult> = null;
	public var sortable:Bool = true;
	public var filterable:Bool = true;
	public var editable:Bool = false;
	public var visible:Bool = true;
	public var frozen:Bool = false;
	public var group:String = null;
	public var operators:Array<FilterOperator> = [Contains, Equals, StartsWith, IsEmpty, NotEmpty];
	public var summary:Null<Array<T>->String> = null;

	public function new(id:String, label:String, accessor:T->Dynamic, ?width:Float = 140) {
		this.id = id;
		this.label = label;
		this.accessor = accessor;
		this.width = width;
	}
}
