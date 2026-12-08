package modcharting.modifiers.modifiers;

import flixel.math.FlxAngle;
import modcharting.modifiers.BaseModifier;
import Note;
import ui.PreferencesMenu;

class StrumLineRotateModifier extends BaseModifier
{
	public function new()
	{
		super("StrumLineRotate");
	}

	override public function initDefaults():Void
	{
		subValues.set("x", 0.0);
		subValues.set("y", 0.0);
		subValues.set("z", 90.0);
	}

	override public function applyMod(result:ModResult, beat:Float, lane:Int):Void
	{
		var keyCount:Int = manager.getKeyCount(strumLineIndex == -1 ? 0 : strumLineIndex);
		if (keyCount <= 0)
			keyCount = 4;

		var laneShit:Int = lane % keyCount;
		var offsetThing:Float = 0.5;
		var halfKeyCount:Float = keyCount / 2;

		if (laneShit < halfKeyCount)
		{
			offsetThing = -0.5;
			laneShit += 1;
		}

		var distFromCenter:Float = (laneShit - halfKeyCount) + offsetThing;

		result.x += -distFromCenter * Note.swagWidth;

		var upscroll:Bool = !PreferencesMenu.getPref("downscroll");
		var q = fromEuler(getSubValue("z"), getSubValue("x"), upscroll ? -getSubValue("y") : getSubValue("y"));

		result.x += q.x * distFromCenter * Note.swagWidth;
		result.y += q.y * distFromCenter * Note.swagWidth;
		result.z += q.z * distFromCenter * Note.swagWidth;
	}

	static function fromEuler(roll:Float, pitch:Float, yaw:Float):{x:Float, y:Float, z:Float, w:Float}
	{
		var cr = Math.cos(roll * FlxAngle.TO_RAD);
		var sr = Math.sin(roll * FlxAngle.TO_RAD);
		var cp = Math.cos(pitch * FlxAngle.TO_RAD);
		var sp = Math.sin(pitch * FlxAngle.TO_RAD);
		var cy = Math.cos(yaw * FlxAngle.TO_RAD);
		var sy = Math.sin(yaw * FlxAngle.TO_RAD);

		return {
			w: cr * cp * cy + sr * sp * sy,
			x: sr * cp * cy - cr * sp * sy,
			y: cr * sp * cy + sr * cp * sy,
			z: cr * cp * sy - sr * sp * cy
		};
	}
}
