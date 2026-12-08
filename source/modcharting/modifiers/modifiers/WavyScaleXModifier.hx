package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyScaleXModifier extends WavyModifier
{
	public function new() super("WavyScaleX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.scaleX += (wavyMath(lane) - 1);
}

