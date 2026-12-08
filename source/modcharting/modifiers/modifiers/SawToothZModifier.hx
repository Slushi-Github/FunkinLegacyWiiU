package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SawToothModifier;
class SawToothZModifier extends SawToothModifier
{
	public function new() super("SawToothZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += sawToothMath(lane, Conductor.songPosition) * value;
}

