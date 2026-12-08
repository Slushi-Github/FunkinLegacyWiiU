package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class BounceYModifier extends BounceModifier
{
	public function new() super("BounceY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += bounceMath(Conductor.songPosition);
}

