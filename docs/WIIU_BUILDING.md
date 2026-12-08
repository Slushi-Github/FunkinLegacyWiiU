# Build instructions

BELOW ARE THE INSTRUCTIONS TO COMPILE FUNKIN' LEGACY FOR THE Wii U!!!

IF YOU JUST WANNA PLAY THE GAME DOWNLOAD A BUILD FROM THE RELEASES PAGE!!!

IF YOU WANNA COMPILE THE GAME YOURSELF CONTINUE READING BELOW!!

## Getting the required things

1. Install Haxe!
2. Follow the guide of how to compile Lime on [Lime-Cafe](https://github.com/Slushi-Github/lime-cafe#how-to-use).

3. Download the haxelibs below:

```bash
haxelib install actuate 1.9.0

haxelib install box2d 1.2.3

haxelib install flixel-addons 2.11.0

haxelib install flixel-demos 3.3.0

haxelib install flixel-templates 2.7.0

haxelib install flixel-tools 1.5.1

haxelib install flixel-ui 2.5.0

haxelib install flixel 4.11.0

haxelib install hscript 2.7.0

haxelib install ini.hx 1.0.0

haxelib install jsonpatch 1.1.0

haxelib install jsonpath 1.1.0

haxelib install layout 1.2.1

haxelib install lime-samples 7.0.0

haxelib install newgrounds 1.3.0

haxelib install openfl-samples 8.7.0

haxelib install format 3.8.0

haxelib install hxp 1.3.1

haxelib git lime https://github.com/Slushi-Github/lime-cafe

haxelib git hxcpp https://github.com/Slushi-Github/hxcpp-cafe

haxelib git openfl https://github.com/Slushi-Github/openfl-cafe

haxelib git polymod https://github.com/larsiusprime/polymod

haxelib git thx.core https://github.com/fponticelli/thx.core
```

4. Then, just run `haxelib run lime test wiiu --ip=YOUR_WIIU_IP`