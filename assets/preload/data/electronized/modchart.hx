// Modchart for Electronized.
// This file lives next to the song JSON, so the game loads it automatically.

var pulse = function(startBeat, interval, count, startProps, endProps, duration, easeFunc)
{
	for (i in 0...count)
	{
		var b = startBeat + (i * interval);

		setMod(b, startProps);
		easeMod(b + 0.001, duration, easeFunc, endProps);
	}
};

//////////////////////////////

var pulseX = function(startBeat, interval, count, amount, duration, easeFunc)
{
	for (i in 0...count)
	{
		var b = startBeat + (i * interval);
		var s = (i % 2 == 0) ? 1 : -1;

		setMod(b, {
			xL: amount * s,
			xD: amount * s,
			xU: -amount * s,
			xR: -amount * s
		});

		easeMod(b + 0.001, duration, easeFunc, {
			xL: 0.0,
			xD: 0.0,
			xU: 0.0,
			xR: 0.0
		});
	}
};

var pulseY = function(startBeat, interval, count, amount, duration, easeFunc)
{
	for (i in 0...count)
	{
		var b = startBeat + (i * interval);
		var s = (i % 2 == 0) ? 1 : -1;

		setMod(b, {
			yL: amount * s,
			yD: amount * s,
			yU: -amount * s,
			yR: -amount * s
		});

		easeMod(b + 0.001, duration, easeFunc, {
			yL: 0.0,
			yD: 0.0,
			yU: 0.0,
			yR: 0.0
		});
	}
};

var pulseZ = function(startBeat, interval, count, amount, duration, easeFunc)
{
	for (i in 0...count)
	{
		var b = startBeat + (i * interval);
		var s = (i % 2 == 0) ? 1 : -1;

		setMod(b, {
			zL: amount * s,
			zD: amount * s,
			zU: -amount * s,
			zR: -amount * s
		});

		easeMod(b + 0.001, duration, easeFunc, {
			zL: 0.0,
			zD: 0.0,
			zU: 0.0,
			zR: 0.0
		});
	}
};

var pulseScale = function(startBeat, interval, count, amount, duration, easeFunc)
{
	for (i in 0...count)
	{
		var b = startBeat + (i * interval);

		var useX = (i % 2 == 0);
		var s = (Math.floor(i / 2) % 2 == 0) ? 1 : -1;

		var sx = 1.0;
		var sy = 1.0;

		if (useX)
			sx = 1.0 + (amount * s);
		else
			sy = 1.0 + (amount * s);

		setMod(b, {
			scaleX: sx,
			scaleY: sy
		});

		easeMod(b + 0.001, duration, easeFunc, {
			scaleX: 1.0,
			scaleY: 1.0
		});
	}
};

var skewActive = function(startBeat, endBeat, window, amount, swing, easeFunc)
{
	var count = Math.floor((endBeat - startBeat) / window);

	for (i in 0...count)
	{
		var b = startBeat + (i * window);
		var dir = (i % 2 == 0) ? 1 : -1;
		var steps = Math.max(2, Math.round(window / swing));
		var seg = window / steps;

		setMod(b, {skewX: 0});

		for (j in 0...steps)
		{
			var t = b + 0.001 + (j * seg);
			var target = 0.0;

			if (j < steps - 1)
				target = ((j % 2 == 0) ? amount : -amount) * dir;

			easeMod(t, seg, easeFunc, {skewX: target});
		}
	}
};

//////////////////////////////

prepareMod('alpha', 'AlphaModifier', 0);
prepareMod('alphaPlayer', 'AlphaModifier', 1);
prepareMod('posX', 'XModifier', 1);
prepareMod('slushi', 'BeatXModifier', 1);
prepareMod('drunk', 'DrunkModifier', 1);
prepareMod('drunkX', 'DrunkXModifier', 1);
prepareMod('lineRotate', 'StrumLineRotateModifier', 1);
prepareMod('wavy', 'WavyZModifier', 1);
prepareMod('scale', 'ScaleModifier', 1);
prepareMod('scaleX', 'ScaleXModifier', 1);
prepareMod('scaleY', 'ScaleYModifier', 1);
prepareMod('angle', 'AngleModifier', 1);
prepareMod('speed', 'SpeedModifier', 1);
prepareMod('skewX', 'SkewXModifier', 1);
prepareMod('shaky', 'ShakyNotesModifier', 1);
prepareMod('invertSine', 'InvertSineModifier', 1);

prepareMod('yL', 'YModifier', 1, 0);
prepareMod('yD', 'YModifier', 1, 1);
prepareMod('yU', 'YModifier', 1, 2);
prepareMod('yR', 'YModifier', 1, 3);

prepareMod('xL', 'XModifier', 1, 0);
prepareMod('xD', 'XModifier', 1, 1);
prepareMod('xU', 'XModifier', 1, 2);
prepareMod('xR', 'XModifier', 1, 3);

prepareMod('zL', 'ZModifier', 1, 0);
prepareMod('zD', 'ZModifier', 1, 1);
prepareMod('zU', 'ZModifier', 1, 2);
prepareMod('zR', 'ZModifier', 1, 3);

//////////////////////////////

setModSubValue('drunkX', 0, {speed: 2.0, offset: 0.4});
setModSubValue('drunk', 0, {speed: 2.0, offset: 0.4});

setMod(0, {alpha: 0.0});

setMod(0, {lineRotate: 1.0});

easeMod(0, 3, FlxEase.quadOut, {posX: -300});

pulse(0, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 1, FlxEase.quadOut);

pulse(2, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 1, FlxEase.quadOut);

pulse(3, 1, 1, {shaky: 2.0}, {shaky: 0.0}, 2, FlxEase.quadOut);

pulse(6, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 2, FlxEase.quadOut);

pulse(10, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 1, FlxEase.quadOut);

pulse(11, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 1, FlxEase.quadOut);

pulse(14, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 2, FlxEase.quadOut);

easeMod(16, 1, FlxEase.quadOut, {slushi: 0.4});

pulse(18, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 2, FlxEase.quadOut);

pulse(19, 1, 1, {shaky: 4.0}, {shaky: 0.0}, 2, FlxEase.quadOut);

easeMod(23, 1, FlxEase.quadOut, {angle: 360});

easeModSubValue('lineRotate', 23, 1, FlxEase.quadInOut, {x: 0.0, y: 0.0, z: 445});

easeMod(28, 0.5, FlxEase.quadOut, {drunkX: 1});

easeMod(29, 0.5, FlxEase.quadOut, {drunkX: -1});

easeMod(31, 1, FlxEase.quadOut, {drunkX: 0});

easeModSubValue('lineRotate', 31, 1, FlxEase.quadInOut, {x: 0.0, y: 0.0, z: 90.0});

easeMod(31, 1, FlxEase.quadOut, {angle: 0});

setModSubValue('wavy', 32, {speed: 2.0, desync: 0.1});

easeMod(32, 1, FlxEase.quadOut, {wavy: 1});

easeMod(32, 1, FlxEase.quadOut, {slushi: 1});

pulse(32, 2, 16, {scale: 2.0}, {scale: 1.0}, 1, FlxEase.quadOut);

for (i in 0...4)
{
	var b = 47 + (i * 0.25);
	var v = (i % 2 == 0) ? 1.2 : 1.0;
	setMod(b, {speed: v});

	setNoteWhite(b, 1.0);
	easeNoteWhite(b + 0.001, 0.25, FlxEase.quadOut, 0.0);

	var av = (i % 2 == 0) ? 10 : -10;
	addEvent(b, function()
	{
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxTween.tween(FlxG.camera, {angle: av}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
	});
}

addEvent(48, function()
{
	FlxTween.cancelTweensOf(FlxG.camera);
	FlxTween.tween(FlxG.camera, {angle: 0}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
});

for (i in 0...4)
{
	var b = 62 + (i * 0.25);
	var v = (i % 2 == 0) ? 1.2 : 1.0;
	setMod(b, {speed: v});

	setNoteWhite(b, 1.0);
	easeNoteWhite(b + 0.001, 0.25, FlxEase.quadOut, 0.0);

	var av = (i % 2 == 0) ? 10 : -10;
	addEvent(b, function()
	{
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxTween.tween(FlxG.camera, {angle: av}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
	});
}

addEvent(63, function()
{
	FlxTween.cancelTweensOf(FlxG.camera);
	FlxTween.tween(FlxG.camera, {angle: 0}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
});

for (i in 0...131)
{
	var b = 64 + (i * 0.5);
	var v = (i % 2 == 0) ? 0.85 : 1.0;
	setMod(b, {speed: v});
}

pulseY(64, 1, 65, 60, 0.6, FlxEase.quadOut);

setHUDMask(64, true, 1.0);
setHUDMask(129, false, 1.0);

easeMod(129, 1, FlxEase.quadOut, {speed: 1});

pulseX(129, 1, 32, 60, 0.6, FlxEase.quadOut);

easeMod(160, 1, FlxEase.quadOut, {wavy: 0});

easeMod(160, 1, FlxEase.quadOut, {slushi: 0});

pulseScale(164, 1, 32, 0.7, 0.6, FlxEase.quadOut);

skewActive(164, 188, 4, 20, 0.5, FlxEase.linear);

easeMod(192, 0.5, FlxEase.linear, {angle: 720});

easeMod(193, 0.5, FlxEase.linear, {angle: 0});

easeMod(194, 0.5, FlxEase.linear, {angle: 720});

easeMod(196, 1, FlxEase.quadOut, {drunk: 1.0});

easeMod(196, 1, FlxEase.quadOut, {invertSine: 0.4});

for (i in 0...4)
{
	var b = 211 + (i * 0.25);
	var v = (i % 2 == 0) ? 1.2 : 1.0;
	setMod(b, {speed: v});

	setNoteWhite(b, 1.0);
	easeNoteWhite(b + 0.001, 0.25, FlxEase.quadOut, 0.0);

	var av = (i % 2 == 0) ? 10 : -10;
	addEvent(b, function()
	{
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxTween.tween(FlxG.camera, {angle: av}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
	});
}

addEvent(212, function()
{
	FlxTween.cancelTweensOf(FlxG.camera);
	FlxTween.tween(FlxG.camera, {angle: 0}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
});

for (i in 0...4)
{
	var b = 226 + (i * 0.25);
	var v = (i % 2 == 0) ? 1.2 : 1.0;
	setMod(b, {speed: v});

	setNoteWhite(b, 1.0);
	easeNoteWhite(b + 0.001, 0.25, FlxEase.quadOut, 0.0);

	var av = (i % 2 == 0) ? 10 : -10;
	addEvent(b, function()
	{
		FlxTween.cancelTweensOf(FlxG.camera);
		FlxTween.tween(FlxG.camera, {angle: av}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
	});
}

addEvent(227, function()
{
	FlxTween.cancelTweensOf(FlxG.camera);
	FlxTween.tween(FlxG.camera, {angle: 0}, Conductor.stepCrochet / 1000, {ease: FlxEase.quadOut});
});

setHUDMask(227, true, 1.0);
setHUDMask(243, false, 1.0);

pulseY(227, 1, 16, 60, 0.6, FlxEase.quadOut);

pulseX(227, 1, 16, 60, 0.6, FlxEase.quadOut);

pulseZ(227, 1, 16, 60, 0.6, FlxEase.quadOut);

easeMod(243, 3, FlxEase.quadOut, {alphaPlayer: 0.0});