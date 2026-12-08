package;

import Song.SwagSong;

/**
 * ...
 * @author
 */

typedef BPMChangeEvent =
{
	var stepTime:Int;
	var songTime:Float;
	var bpm:Float;
}

class Conductor
{
	public static var bpm:Float = 100;
	public static var crochet:Float = ((60 / bpm) * 1000); // beats in milliseconds
	public static var stepCrochet:Float = crochet / 4; // steps in milliseconds

	#if wiiu
	private static var _songPosition:Float = 0;
	public static var songPosition(get, set):Float;
	#else
	public static var songPosition:Float;
	#end

	public static var lastSongPos:Float;
	public static var offset:Float = 0;

	#if wiiu
	private static var _timeMultiplier:Float = 1.0;
	private static var _lastReportedTime:Float = 0;
	private static var _lastRealTime:Int = 0;
	private static var _calibrationSamples:Int = 0;
	private static var _accumulatedRatio:Float = 0;
	#end

	public static var safeFrames:Int = 10;
	public static var safeZoneOffset:Float = (safeFrames / 60) * 1000; // is calculated in create(), is safeFrames in milliseconds

	public static var bpmChangeMap:Array<BPMChangeEvent> = [];

	public function new()
	{
	}

	/**
	 * Clears the timing/calibration state without changing the compensation
	 * itself. Call it when starting a new song or entering a state that
	 * starts its own timeline, so values from the previous chart can't leak.
	 */
	public static function resetTiming(startPosition:Float = 0, resetMultiplier:Bool = true):Void
	{
		#if wiiu
		_songPosition = startPosition;
		_lastReportedTime = startPosition;
		_lastRealTime = openfl.Lib.getTimer();
		_calibrationSamples = 0;
		_accumulatedRatio = 0;
		if (resetMultiplier)
			_timeMultiplier = 1.0;
		#else
		songPosition = startPosition;
		#end
		lastSongPos = startPosition;
	}

	#if wiiu
	private static function get_songPosition():Float
	{
		return _songPosition;
	}

	private static function set_songPosition(value:Float):Float
	{
		if (value < 0)
		{
			_lastReportedTime = value;
			_lastRealTime = openfl.Lib.getTimer();
			_songPosition = value;
			return _songPosition;
		}

		var currentRealTime:Int = openfl.Lib.getTimer();

		if (value < _lastReportedTime - 1000)
		{
			// A big backwards jump (song start/seek) must not feed garbage
			// into the calibration. Rebase and skip this sample.
			_calibrationSamples = 0;
			_accumulatedRatio = 0;
			_lastReportedTime = value;
			_lastRealTime = currentRealTime;
			_songPosition = value * _timeMultiplier;
			return _songPosition;
		}

		var realDelta:Float = (currentRealTime - _lastRealTime) / 1000.0;
		var reportedDelta:Float = (value - _lastReportedTime) / 1000.0;

		if (reportedDelta > 0.01 && realDelta > 0.01)
		{
			var ratio:Float = realDelta / reportedDelta;

			// One outlier must not poison the average (and the displayed
			// time speed) for the rest of the song.
			if (ratio < 0.5)
				ratio = 0.5;
			if (ratio > 2.0)
				ratio = 2.0;

			_accumulatedRatio += ratio;
			_calibrationSamples++;

			if (_calibrationSamples >= 10 && _calibrationSamples % 10 == 0)
			{
				_timeMultiplier = _accumulatedRatio / _calibrationSamples;

				if (_timeMultiplier < 0.5)
					_timeMultiplier = 0.5;
				if (_timeMultiplier > 2.0)
					_timeMultiplier = 2.0;
			}
		}

		_lastReportedTime = value;
		_lastRealTime = currentRealTime;

		_songPosition = value * _timeMultiplier;
		return _songPosition;
	}
	#end

	public static function mapBPMChanges(song:SwagSong)
	{
		bpmChangeMap = [];

		var curBPM:Float = song.bpm;
		var totalSteps:Int = 0;
		var totalPos:Float = 0;
		for (i in 0...song.notes.length)
		{
			if(song.notes[i].changeBPM && song.notes[i].bpm != curBPM)
			{
				curBPM = song.notes[i].bpm;
				var event:BPMChangeEvent = {
					stepTime: totalSteps,
					songTime: totalPos,
					bpm: curBPM
				};
				bpmChangeMap.push(event);
			}

			var deltaSteps:Int = song.notes[i].lengthInSteps;
			totalSteps += deltaSteps;
			totalPos += ((60 / curBPM) * 1000 / 4) * deltaSteps;
		}
		trace("new BPM map BUDDY " + bpmChangeMap);
	}

	public static function changeBPM(newBpm:Float)
	{
		bpm = newBpm;

		crochet = ((60 / bpm) * 1000);
		stepCrochet = crochet / 4;
	}
}
