package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class TanBounceAngleModifier extends BounceModifier
{
	public function new() super("TanBounceAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += tanBounceMath(Conductor.songPosition);
}
