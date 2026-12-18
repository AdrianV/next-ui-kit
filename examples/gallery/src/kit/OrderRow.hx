package kit;

class OrderRow {
	public var id:String;
	public var customer:String;
	public var region:String;
	public var amount:Float;
	public var status:String;
	public var date:String;
	public var notes:String;

	public function new(id:String, customer:String, region:String, amount:Float, status:String, date:String, ?notes:String = "") {
		this.id = id;
		this.customer = customer;
		this.region = region;
		this.amount = amount;
		this.status = status;
		this.date = date;
		this.notes = notes;
	}
}
