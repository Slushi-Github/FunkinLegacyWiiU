package modcharting.modifiers.modifiers;

import flixel.FlxG;
import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SineModifier;
class SineXModifier extends SineModifier
{
	public function new() super("SineX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += sineMath(lane);
}

