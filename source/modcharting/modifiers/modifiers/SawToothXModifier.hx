package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SawToothModifier;
class SawToothXModifier extends SawToothModifier
{
	public function new() super("SawToothX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += sawToothMath(lane, Conductor.songPosition) * value;
}

