package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.BounceModifier;
class BounceXModifier extends BounceModifier
{
	public function new() super("BounceX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += bounceMath(Conductor.songPosition);
}

