package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyXModifier extends WavyModifier
{
	public function new() super("WavyX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += wavyMath(lane);
}

