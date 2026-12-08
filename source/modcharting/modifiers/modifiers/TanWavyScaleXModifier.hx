package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class TanWavyScaleXModifier extends WavyModifier
{
	public function new() super("TanWavyScaleX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleX += (tanWavyMath(lane) - 1);
}

