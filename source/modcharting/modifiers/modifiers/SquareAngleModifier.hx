package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SquareModifier;
class SquareAngleModifier extends SquareModifier
{
	public function new() super("SquareAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += squareMath(lane, Conductor.songPosition) * value;
}
