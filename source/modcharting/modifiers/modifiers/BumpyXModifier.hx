package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class BumpyXModifier extends BumpyModifier
{
	public function new() super("BumpyX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += bumpyMath(Conductor.songPosition);
}

