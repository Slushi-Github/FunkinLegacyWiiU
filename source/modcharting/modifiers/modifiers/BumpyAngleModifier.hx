package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BumpyModifier;
class BumpyAngleModifier extends BumpyModifier
{
	public function new() super("BumpyAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += bumpyMath(Conductor.songPosition);
}

