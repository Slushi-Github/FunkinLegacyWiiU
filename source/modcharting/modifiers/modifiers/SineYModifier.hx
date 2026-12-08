package modcharting.modifiers.modifiers;

import flixel.FlxG;
import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SineModifier;
class SineYModifier extends SineModifier
{
	public function new() super("SineY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += sineMath(lane);
}

