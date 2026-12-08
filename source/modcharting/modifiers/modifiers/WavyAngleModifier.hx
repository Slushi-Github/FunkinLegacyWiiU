package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.WavyModifier;
class WavyAngleModifier extends WavyModifier
{
	public function new() super("WavyAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += wavyMath(lane);
}

