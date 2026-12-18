package kit;

import nextui.Align;
import nextui.Tone;
import nextui.data.Column;
import nextui.data.DataSource;
import nextui.data.FilterOperator;
import nextui.feedback.Badge;
import nextui.util.Locale;

/** Sample local data sources for the DataTable fixture. */
class GridData {
	public static function orderColumns():Array<Column<OrderRow>> {
		var id:Column<OrderRow> = new Column("id", "Order", (row:OrderRow) -> row.id, 90);
		id.frozen = true;
		var customer:Column<OrderRow> = new Column("customer", "Customer", (row:OrderRow) -> row.customer, 150);
		customer.editable = true;
		var region:Column<OrderRow> = new Column("region", "Region", (row:OrderRow) -> row.region, 100);
		var amount:Column<OrderRow> = new Column("amount", "Amount", (row:OrderRow) -> row.amount, 120);
		amount.formatter = (value, row) -> Locale.English.formatMoney(cast value, null, 2);
		amount.editable = true;
		amount.align = Align.End;
		amount.operators = [FilterOperator.Equals, FilterOperator.GreaterThan, FilterOperator.LessThan, FilterOperator.NotEmpty];
		amount.summary = rows -> {
			var total = 0.0;
			for (row in rows) total += row.amount;
			return Locale.English.formatMoney(total);
		};
		var status:Column<OrderRow> = new Column("status", "Status", (row:OrderRow) -> row.status, 100);
		status.renderer = (value, row) -> statusBadge(row);
		status.align = Align.Center;
		var date:Column<OrderRow> = new Column("date", "Date", (row:OrderRow) -> row.date, 110);
		return [id, customer, region, amount, status, date];
	}

	static function statusBadge(row:OrderRow):coconut.ui.RenderResult {
		return StatusBadge.fromHxx({}, {row: row});
	}

	public static function orders():DataSource<OrderRow> {
		var rows = [
			new OrderRow("ORD-1001", "Alpha Corp", "North", 1200.50, "Paid", "2026-01-05", "First order"),
			new OrderRow("ORD-1002", "Beta LLC", "South", 850.00, "Open", "2026-01-06", "Second order"),
			new OrderRow("ORD-1003", "Gamma Inc", "East", 2400.00, "Overdue", "2026-01-07", "Third order"),
			new OrderRow("ORD-1004", "Alpha Corp", "West", 150.25, "Paid", "2026-01-08", "Fourth order"),
			new OrderRow("ORD-1005", "Delta Co", "North", 99.99, "Open", "2026-01-09", "Fifth order"),
			new OrderRow("ORD-1006", "Beta LLC", "East", 3200.00, "Paid", "2026-01-10", "Sixth order"),
			new OrderRow("ORD-1007", "Gamma Inc", "South", 475.75, "Overdue", "2026-01-11", "Seventh order"),
			new OrderRow("ORD-1008", "Epsilon Ltd", "West", 1250.00, "Open", "2026-01-12", "Eighth order"),
			new OrderRow("ORD-1009", "Zeta Group", "North", 60.00, "Paid", "2026-01-13", "Ninth order"),
			new OrderRow("ORD-1010", "Alpha Corp", "South", 1800.00, "Open", "2026-01-14", "Tenth order")
		];
		return new DataSource(rows, orderColumns(), {rowKey: row -> row.id, pageSize: 4});
	}

	public static function bigColumns():Array<Column<OrderRow>> {
		var id:Column<OrderRow> = new Column("id", "Order", (row:OrderRow) -> row.id, 110);
		var customer:Column<OrderRow> = new Column("customer", "Customer", (row:OrderRow) -> row.customer, 180);
		var amount:Column<OrderRow> = new Column("amount", "Amount", (row:OrderRow) -> row.amount, 120);
		amount.formatter = (value, row) -> Locale.English.formatMoney(cast value, null, 2);
		var status:Column<OrderRow> = new Column("status", "Status", (row:OrderRow) -> row.status, 100);
		return [id, customer, amount, status];
	}

	public static function big():DataSource<OrderRow> {
		var rows:Array<OrderRow> = [];
		var regions = ["North", "South", "East", "West"];
		var statuses = ["Paid", "Open", "Overdue"];
		for (i in 1...1201) {
			var label = StringTools.lpad(Std.string(i), "0", 4);
			rows.push(new OrderRow("ROW-" + label, "Customer " + i, regions[i % 4], i * 10.0, statuses[i % 3], "2026-02-" + StringTools.lpad(Std.string((i % 28) + 1), "0", 2)));
		}
		return new DataSource(rows, bigColumns(), {rowKey: row -> row.id, pageSize: 10});
	}

	/** 5,000-row source for the virtual-scrolling grid (all rows live in the source; the table windows the DOM). */
	public static function virtualColumns():Array<Column<OrderRow>> {
		var id:Column<OrderRow> = new Column("id", "Order", (row:OrderRow) -> row.id, 100);
		id.frozen = true;
		var customer:Column<OrderRow> = new Column("customer", "Customer", (row:OrderRow) -> row.customer, 170);
		customer.frozen = true;
		var region:Column<OrderRow> = new Column("region", "Region", (row:OrderRow) -> row.region, 110);
		var amount:Column<OrderRow> = new Column("amount", "Amount", (row:OrderRow) -> row.amount, 130);
		amount.formatter = (value, row) -> Locale.English.formatMoney(cast value, null, 2);
		amount.align = Align.End;
		amount.operators = [FilterOperator.Equals, FilterOperator.GreaterThan, FilterOperator.LessThan];
		var status:Column<OrderRow> = new Column("status", "Status", (row:OrderRow) -> row.status, 100);
		status.renderer = (value, row) -> statusBadge(row);
		status.align = Align.Center;
		var date:Column<OrderRow> = new Column("date", "Date", (row:OrderRow) -> row.date, 110);
		var notes:Column<OrderRow> = new Column("notes", "Notes", (row:OrderRow) -> row.notes, 320);
		return [id, customer, region, amount, status, date, notes];
	}

	public static function virtual():DataSource<OrderRow> {
		var rows:Array<OrderRow> = [];
		var customers = ["Alpha Corp", "Beta LLC", "Gamma Inc", "Delta Co", "Epsilon Ltd", "Zeta Group", "Omega Works", "Theta Labs"];
		var regions = ["North", "South", "East", "West"];
		var statuses = ["Paid", "Open", "Overdue"];
		for (i in 1...5001) {
			var label = StringTools.lpad(Std.string(i), "0", 5);
			rows.push(new OrderRow("V-" + label, customers[i % 8], regions[i % 4], (i * 37 % 9500) / 10.0 + 10.0, statuses[i % 3], "2026-03-" + StringTools.lpad(Std.string((i % 28) + 1), "0", 2), "Virtual row " + label));
		}
		return new DataSource(rows, virtualColumns(), {rowKey: row -> row.id, pageSize: 5000});
	}

	public static function fixedColumns():Array<Column<OrderRow>> {
		var id:Column<OrderRow> = new Column("id", "Order", (row:OrderRow) -> row.id, 95);
		id.frozen = true;
		var customer:Column<OrderRow> = new Column("customer", "Customer", (row:OrderRow) -> row.customer, 165);
		customer.frozen = true;
		var region:Column<OrderRow> = new Column("region", "Region", (row:OrderRow) -> row.region, 105);
		var amount:Column<OrderRow> = new Column("amount", "Amount", (row:OrderRow) -> row.amount, 130);
		amount.formatter = (value, row) -> Locale.English.formatMoney(cast value, null, 2);
		amount.align = Align.End;
		var status:Column<OrderRow> = new Column("status", "Status", (row:OrderRow) -> row.status, 100);
		status.renderer = (value, row) -> statusBadge(row);
		status.align = Align.Center;
		var date:Column<OrderRow> = new Column("date", "Date", (row:OrderRow) -> row.date, 110);
		var hub:Column<OrderRow> = new Column("hub", "Hub", (row:OrderRow) -> row.region + " hub", 130);
		var stage:Column<OrderRow> = new Column("stage", "Stage", (row:OrderRow) -> row.status, 110);
		var notes:Column<OrderRow> = new Column("notes", "Notes", (row:OrderRow) -> row.notes, 380);
		return [id, customer, region, amount, status, date, hub, stage, notes];
	}

	public static function lookupColumns():Array<Column<OrderRow>> {
		var id:Column<OrderRow> = new Column("id", "ID", (row:OrderRow) -> row.id, 90);
		var customer:Column<OrderRow> = new Column("customer", "Customer", (row:OrderRow) -> row.customer, 190);
		var region:Column<OrderRow> = new Column("region", "Region", (row:OrderRow) -> row.region, 100);
		var status:Column<OrderRow> = new Column("status", "Status", (row:OrderRow) -> row.status, 90);
		status.renderer = (value, row) -> statusBadge(row);
		status.align = Align.Center;
		return [id, customer, region, status];
	}

	/** Compact rows for lookup/autocomplete/virtual-grid fixtures. */
	public static function lookup(count:Int = 2000):DataSource<OrderRow> {
		var rows:Array<OrderRow> = [];
		var regions = ["North", "South", "East", "West"];
		var statuses = ["Paid", "Open", "Overdue"];
		for (i in 1...count + 1) {
			var label = StringTools.lpad(Std.string(i), "0", 4);
			rows.push(new OrderRow("C-" + label, "Customer " + i, regions[i % 4], i * 10.0, statuses[i % 3], "2026-05-" + StringTools.lpad(Std.string((i % 28) + 1), "0", 2), "Lookup row " + label));
		}
		return new DataSource(rows, lookupColumns(), {rowKey: row -> row.id, pageSize: 20});
	}

	public static function fixed():DataSource<OrderRow> {
		var rows:Array<OrderRow> = [];
		var customers = ["Alpha Corp", "Beta LLC", "Gamma Inc", "Delta Co", "Epsilon Ltd", "Zeta Group"];
		var regions = ["North", "South", "East", "West"];
		var statuses = ["Paid", "Open", "Overdue"];
		for (i in 1...19) {
			var label = StringTools.lpad(Std.string(i), "0", 3);
			rows.push(new OrderRow("F-" + label, customers[i % 6], regions[i % 4], i * 123.45, statuses[i % 3], "2026-04-" + StringTools.lpad(Std.string((i % 28) + 1), "0", 2), "Read-only fixed column row " + label));
		}
		return new DataSource(rows, fixedColumns(), {rowKey: row -> row.id, pageSize: 18});
	}
}
