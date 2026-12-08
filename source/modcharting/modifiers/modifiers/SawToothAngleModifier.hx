package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.SawToothModifier;
class SawToothAngleModifier extends SawToothModifier
{
	public function new() super("SawToothAngle");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.angle += sawToothMath(lane, Conductor.songPosition) * value;
}
