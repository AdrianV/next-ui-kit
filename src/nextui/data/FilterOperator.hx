package nextui.data;

enum abstract FilterOperator(String) from String to String {
	var Contains = "contains";
	var Equals = "equals";
	var StartsWith = "startsWith";
	var GreaterThan = "gt";
	var LessThan = "lt";
	var IsEmpty = "empty";
	var NotEmpty = "notEmpty";
}
