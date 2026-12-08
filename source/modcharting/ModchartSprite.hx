package modcharting;

import flixel.FlxCamera;
import flixel.FlxSprite;
import flixel.graphics.frames.FlxFrame.FlxFrameAngle;
import flixel.math.FlxAngle;

/**
 * FlxSprite with skew support for modcharts.
 *
 * FlxSprite has no native skew, so this class rebuilds the same transform
 * matrix as FlxSprite.drawComplex() and inserts a shear matrix between the
 * scale and the rotation.
 */
class ModchartSprite extends FlxSprite
{
	public var skewX:Float = 0;
	public var skewY:Float = 0;

	var _skewMatrix:openfl.geom.Matrix = new openfl.geom.Matrix();

	override public function isSimpleRender(?camera:FlxCamera):Bool
	{
		if (skewX != 0 || skewY != 0)
			return false;
		return super.isSimpleRender(camera);
	}

	override function drawComplex(camera:FlxCamera):Void
	{
		_frame.prepareMatrix(_matrix, FlxFrameAngle.ANGLE_0, checkFlipX(), checkFlipY());
		_matrix.translate(-origin.x, -origin.y);
		_matrix.scale(scale.x, scale.y);

		if (bakedRotationAngle <= 0)
		{
			updateTrig();

			if (angle != 0)
				_matrix.rotateWithTrig(_cosAngle, _sinAngle);
		}

		if (skewX != 0 || skewY != 0)
		{
			_skewMatrix.identity();
			_skewMatrix.b = Math.tan(skewY * FlxAngle.TO_RAD);
			_skewMatrix.c = Math.tan(skewX * FlxAngle.TO_RAD);
			_matrix.concat(_skewMatrix);
		}

		_point.add(origin.x, origin.y);
		_matrix.translate(_point.x, _point.y);

		if (isPixelPerfectRender(camera))
		{
			_matrix.tx = Math.floor(_matrix.tx);
			_matrix.ty = Math.floor(_matrix.ty);
		}

		camera.drawPixels(_frame, framePixels, _matrix, colorTransform, blend, antialiasing, shader);
	}
}
