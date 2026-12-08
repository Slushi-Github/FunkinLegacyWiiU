package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class BounceAngleModifier extends BounceModifier
{
	public function new() super("BounceAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += bounceMath(Conductor.songPosition);
}

