package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class TanWavyZModifier extends WavyModifier
{
	public function new() super("TanWavyZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += tanWavyMath(lane);
}

