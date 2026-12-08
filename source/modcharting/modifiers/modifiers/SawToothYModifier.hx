package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SawToothModifier;
class SawToothYModifier extends SawToothModifier
{
	public function new() super("SawToothY");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.y += sawToothMath(lane, Conductor.songPosition) * value;
}

