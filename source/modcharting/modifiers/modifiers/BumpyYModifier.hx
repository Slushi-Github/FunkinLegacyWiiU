package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class BumpyYModifier extends BumpyModifier
{
	public function new() super("BumpyY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += bumpyMath(Conductor.songPosition);
}

