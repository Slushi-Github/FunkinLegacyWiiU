package modcharts;

import modcharting.ModchartManager;

using StringTools;

/**
 * Entry point for modcharts.
 *
 * A song has a modchart when:
 *  - it has a hardcoded setup here (currently only "Test"), or
 *  - it has a script next to its JSON: data/<song>/modchart.hx
 *
 * The hardcoded setups live in setup(); HScript files are loaded separately
 * by PlayState through ModchartScript.
 */
class ModchartRegistry
{
	public static function hasModchart(song:String):Bool
	{
		return switch (normalize(song))
		{
			default: ModchartScript.existsFor(song);
		};
	}

	public static function setup(manager:ModchartManager):Void
	{
		if (manager == null)
			return;

		var song = PlayState.SONG == null ? '' : PlayState.SONG.song;

		switch (normalize(song))
		{
			default:

		}
	}

	static function normalize(song:String):String
	{
		if (song == null)
			return '';
		return song.toLowerCase().replace(' ', '-');
	}
}
