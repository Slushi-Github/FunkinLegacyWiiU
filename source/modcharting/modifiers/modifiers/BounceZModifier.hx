package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class BounceZModifier extends BounceModifier
{
	public function new() super("BounceZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += bounceMath(Conductor.songPosition);
}

