package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class TanBumpyAngleModifier extends BumpyModifier
{
	public function new() super("TanBumpyAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += tanBumpyMath(Conductor.songPosition);
}
