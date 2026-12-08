package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class TanBounceXModifier extends BounceModifier
{
	public function new() super("TanBounceX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += tanBounceMath(Conductor.songPosition);
}

