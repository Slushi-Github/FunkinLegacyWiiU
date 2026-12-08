package modcharting.modifiers.modifiers;

import flixel.FlxG;
import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SineModifier;
class SineAngleModifier extends SineModifier
{
	public function new() super("SineAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += sineMath(lane);
}
