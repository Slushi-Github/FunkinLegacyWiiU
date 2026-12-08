package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class TanWavyScaleYModifier extends WavyModifier
{
	public function new() super("TanWavyScaleY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleY += (tanWavyMath(lane) - 1);
}
