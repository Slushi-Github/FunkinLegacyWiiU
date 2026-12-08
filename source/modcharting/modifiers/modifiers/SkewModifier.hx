package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import ui.PreferencesMenu;

class SkewModifier extends BaseModifier
{
	public function new()
	{
		super("Skew");
	}

	override public function initDefaults():Void
	{
		subValues.set("x", 0.0);
		subValues.set("y", 0.0);
		subValues.set("xDmod", 0.0);
		subValues.set("yDmod", 0.0);
	}

	override public function isActive():Bool
	{
		return value != 0
			|| getSubValue("x") != 0
			|| getSubValue("y") != 0
			|| getSubValue("xDmod") != 0
			|| getSubValue("yDmod") != 0;
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var daswitch:Float = PreferencesMenu.getPref("downscroll") ? 1 : -1;

		result.skewX += getSubValue("x") + (getSubValue("xDmod") * daswitch);
		result.skewY += getSubValue("y") + (getSubValue("yDmod") * daswitch);
	}
}
