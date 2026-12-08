package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SquareModifier;
class SquareYModifier extends SquareModifier
{
	public function new() super("SquareY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += squareMath(lane, Conductor.songPosition) * value;
}

