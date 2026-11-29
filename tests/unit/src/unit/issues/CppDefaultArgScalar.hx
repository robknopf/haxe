package unit.issues;

private class Base {
	public function new() {}

	public function scale(x:Float = 2.0):Float {
		return x;
	}

	public function shift(?x:Float = 1.0):Float {
		return x;
	}
}

private class Child extends Base {
	override public function scale(x:Float = 5.0):Float {
		return x * 10;
	}

	override public function shift(?x:Float):Float {
		return x == null ? -1 : x;
	}
}

private interface Scaler {
	function scaleBy(?x:Float):Float;
}

private class ScalerImpl implements Scaler {
	public function new() {}

	public function scaleBy(?x:Float = 3.0):Float {
		return 1 / x;
	}
}

class CppDefaultArgScalar extends Test {
	static function inverse(x:Float = 2.0):Float {
		return 1 / x;
	}

	static function inverseOptional(?x:Float = 2.0):Float {
		return 1 / x;
	}

	function inverseOf(x:Float = 2.0):Float {
		return 1 / x;
	}

	function test() {
		// A Float argument with a constant default keeps its sign at zero, where it isn't boxed (passed as Dynamic or Null<Float>).
		eq(Math.NEGATIVE_INFINITY, inverse(-0.0));
		eq(Math.NEGATIVE_INFINITY, inverseOf(-0.0));
		eq(0.5, inverse());
		eq(0.5, inverseOptional());
		eq(0.5, inverseOf());
		// A null takes the default, called directly or through a function value.
		eq(0.5, inverseOptional(null));
		var f:Dynamic = inverseOptional;
		eq(0.5, f(null));
		eq(0.5, f());
		var g:Dynamic = inverse;
		eq(0.5, g(null));
		eq(0.5, Reflect.callMethod(this, Reflect.field(this, "inverseOf"), [null]));
		// Overrides with another default or none, and an interface's method, take their own.
		var base:Base = new Child();
		eq(50.0, base.scale());
		eq(-10.0, base.scale(-1));
		eq(-1.0, base.shift());
		eq(4.0, base.shift(4));
		eq(1.0, new Base().shift());
		var scaler:Scaler = new ScalerImpl();
		eq(1 / 3, scaler.scaleBy());
		var d:Dynamic = new Child();
		eq(50.0, d.scale());
		eq(-1.0, d.shift());
	}
}
