package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.DigitalModifier;
class DigitalAngleModifier extends DigitalModifier
{
	public function new() super("DigitalAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += digitalMath(Conductor.songPosition) * value;
}
