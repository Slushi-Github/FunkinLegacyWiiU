package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagZModifier extends ZigZagModifier
{
	public function new() super("ZigZagZ");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.z += zigZagMath(lane, Conductor.songPosition) * value;
}

