package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SquareModifier;
class SquareXModifier extends SquareModifier
{
	public function new() super("SquareX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += squareMath(lane, Conductor.songPosition) * value;
}

