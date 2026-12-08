package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class TanBounceZModifier extends BounceModifier
{
	public function new() super("TanBounceZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += tanBounceMath(Conductor.songPosition);
}

