package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SquareModifier;
class SquareZModifier extends SquareModifier
{
	public function new() super("SquareZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += squareMath(lane, Conductor.songPosition) * value;
}

