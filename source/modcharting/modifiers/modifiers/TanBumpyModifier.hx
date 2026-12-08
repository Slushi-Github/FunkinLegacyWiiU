package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class TanBumpyModifier extends BumpyModifier
{
	public function new() super("TanBumpy");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += tanBumpyMath(Conductor.songPosition);
}

