package modcharting.modifiers.modifiers;

import flixel.math.FlxMath;
import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.DigitalModifier;
class DigitalZModifier extends DigitalModifier
{
	public function new() super("DigitalZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += (digitalMath(Conductor.songPosition) * value) * (Note.swagWidth / 2.0);
}

