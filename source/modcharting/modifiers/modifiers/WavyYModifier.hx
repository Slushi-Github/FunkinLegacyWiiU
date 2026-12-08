package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyYModifier extends WavyModifier
{
	public function new() super("WavyY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += wavyMath(lane);
}

