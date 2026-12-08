package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyZModifier extends WavyModifier
{
	public function new() super("WavyZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += wavyMath(lane);
}

