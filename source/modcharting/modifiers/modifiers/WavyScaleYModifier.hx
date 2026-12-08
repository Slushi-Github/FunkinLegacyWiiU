package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyScaleYModifier extends WavyModifier
{
	public function new() super("WavyScaleY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleY += (wavyMath(lane) - 1);
}

