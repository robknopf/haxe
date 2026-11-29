package unit.issues;

class CppStaticClosureInit extends Test {
	static var stored:() -> Int;

	static function __init__() {
		stored = answer;
	}

	static function answer():Int {
		return 42;
	}

	function test() {
		// A static function stored as a value by an __init__ is callable.
		t(stored != null);
		eq(42, stored());
	}
}
