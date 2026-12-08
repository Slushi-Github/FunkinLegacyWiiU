package modcharting.modifiers.modifiers;

import flixel.FlxG;
import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SineModifier;
class SineZModifier extends SineModifier
{
	public function new() super("SineZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += sineMath(lane);
}

