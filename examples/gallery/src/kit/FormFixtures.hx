package kit;

import nextui.forms.FormState;
import nextui.forms.Rules;

/** Shared form fixture factory (kept out of the View graph so stories can build forms without pulling in KitDemoView). */
class FormFixtures {
	public static function createForm():FormState {
		var fields = ["name", "email", "confirmEmail", "amount", "percent", "quantity", "role", "roles", "combo", "priority", "date", "time", "datetime", "color", "score", "active", "notify", "notes", "hidden"];
		var initial:Map<String, Dynamic> = [
			"name" => "",
			"email" => "",
			"confirmEmail" => "",
			"amount" => 1234.5,
			"percent" => 12.5,
			"quantity" => 2.0,
			"role" => "",
			"roles" => [],
			"combo" => "",
			"priority" => "normal",
			"date" => "2026-12-15",
			"time" => "09:30",
			"datetime" => "2026-12-15T09:30",
			"color" => "#1f5fd6",
			"score" => 50.0,
			"active" => true,
			"notify" => true,
			"notes" => "",
			"hidden" => "token-1"
		];
		var rules = [
			Rules.required("name", "Name is required"),
			Rules.minLength("name", 2, "Name needs at least 2 characters"),
			Rules.required("email", "Email is required"),
			Rules.email("email", "Enter a valid email"),
			Rules.required("confirmEmail", "Confirm the email"),
			Rules.custom("confirmEmail", (value, ctx) -> Std.string(value) == Std.string(ctx.value("email")) ? null : "Emails must match"),
			Rules.customAsync("email", (_, _) -> tink.core.Promise.resolve(null)),
			Rules.required("role", "Choose a role"),
			Rules.min("amount", 0, "Amount cannot be negative"),
			Rules.min("score", 0, "Score cannot be below 0"),
			Rules.max("score", 100, "Score cannot exceed 100")
		];
		return new FormState(fields, initial, rules);
	}
}
