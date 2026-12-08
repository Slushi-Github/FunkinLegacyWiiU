package modcharting.modifiers.modifiers;

import modcharting.modifiers.BaseModifier;
import Note;

import modcharting.modifiers.modifiers.ZigZagModifier;
class ZigZagXModifier extends ZigZagModifier
{
	public function new() super("ZigZagX");
	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void result.x += zigZagMath(lane, Conductor.songPosition) * value;
}

