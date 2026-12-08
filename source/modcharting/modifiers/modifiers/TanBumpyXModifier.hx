package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class TanBumpyXModifier extends BumpyModifier
{
	public function new() super("TanBumpyX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += tanBumpyMath(Conductor.songPosition);
}

