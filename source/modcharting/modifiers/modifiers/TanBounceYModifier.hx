package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class TanBounceYModifier extends BounceModifier
{
	public function new() super("TanBounceY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += tanBounceMath(Conductor.songPosition);
}

