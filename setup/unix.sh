#!/bin/sh
# SETUP FOR MAC AND LINUX SYSTEMS!!!
# REMINDER THAT YOU NEED HAXE INSTALLED PRIOR TO USING THIS
# https://haxe.org/download
echo Installing dependencies...
echo This might take a few moments depending on your internet speed.
haxelib --quiet git hxcpp https://github.com/th2l-devs/hxcpp
haxelib --quiet git lime https://github.com/th2l-devs/lime
haxelib --quiet git openfl https://github.com/th2l-devs/openfl
haxelib --quiet git flixel https://github.com/th2l-devs/flixel
haxelib --quiet git flixel-addons https://github.com/th2l-devs/flixel-addons
haxelib --quiet git flixel-tools https://github.com/th2l-devs/flixel-tools
# haxelib --quiet git SScript https://github.com/th2l-devs/SScript
haxelib --quiet git flxanimate https://github.com/th2l-devs/flxanimate
haxelib --quiet git linc_luajit https://github.com/th2l-devs/linc_luajit
haxelib --quiet git hxdiscord_rpc https://github.com/th2l-devs/hxdiscord_rpc
haxelib --quiet git hxvlc https://github.com/th2l-devs/hxvlc
echo Finished!
