package modcharting;

import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;

/**
 * Small adapter that represents one side of the strum line in this engine.
 */
class ModchartLane
{
	/**
	 * The receptor sprites that belong to this lane.
	 */
	public var strums:FlxTypedGroup<FlxSprite>;

	/**
	 * Base speed of this lane. The engine scroll speed is still SONG.speed;
	 * this multiplier is applied on top of it by the Speed modifier.
	 */
	public var speed:Float = 1.0;

	public function new(strums:FlxTypedGroup<FlxSprite>, ?speed:Float = 1.0)
	{
		this.strums = strums;
		this.speed = speed;
	}

	public function getLength():Int
	{
		return strums == null ? 0 : strums.members.length;
	}
}
