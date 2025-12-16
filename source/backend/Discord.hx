package backend;

#if DISCORD_ALLOWED
import Sys.sleep;
import sys.thread.Thread;
import lime.app.Application;

import hxdiscord_rpc.Discord;
import hxdiscord_rpc.Types;
import flixel.util.FlxStringUtil;

class DiscordClient
{
	public static var isInitialized:Bool = false;
	private inline static final _defaultID:String = "1312458771460521994";
	public static var clientID(default, set):String = _defaultID;
	private static var presence:DiscordRichPresence = new DiscordRichPresence();
	private static var discordHandlers:DiscordEventHandlers;
	// hides this field from scripts and reflection in general
	@:unreflective private static var __thread:Thread;

	public static function check()
	{
		if(ClientPrefs.data.discordRPC) initialize();
		else if(isInitialized) shutdown();
	}
	
	public static function prepare()
	{
		if (!isInitialized && ClientPrefs.data.discordRPC)
			initialize();

		Application.current.window.onClose.add(function() {
			if(isInitialized) shutdown();
		});
	}

	public dynamic static function shutdown()
	{
		isInitialized = false;
		Discord.Shutdown();
	}

	public static var discordUsername:String = "";
	public static var discordUserId:String = "";

	public static var onReadyCallbacks:Array<Void->Void> = [];

	private static function onReady(request:cpp.RawConstPointer<DiscordUser>):Void {
		final user = request[0];
		final username:String = user.username;
		final globalName:String = user.username;
		final discriminator:Int = Std.parseInt(user.discriminator);
	
		discordUsername = user.username;
		discordUserId = user.userId;
	
		presence.type = DiscordActivityType_Watching;
	
		var message = 'Connected to User ';
		if (discriminator != 0)
			message += '[$username#$discriminator] ($globalName)';
		else
			message += '[@$username] ($globalName)';
	
		trace(message);

		for (callback in onReadyCallbacks) callback();
		onReadyCallbacks = [];
	
		var button1:DiscordButton = new DiscordButton();
		button1.label = "Download";
		button1.url = "https://gamebanana.com/mods/557282";
		presence.buttons[0] = button1;
	
		var button2:DiscordButton = new DiscordButton();
		button2.label = "Discord Server";
		button2.url = "https://discord.gg/edwfyv7BaH";
		presence.buttons[1] = button2;
	
		changePresence();
	}
	

	private static function onError(errorCode:Int, message:cpp.ConstCharStar):Void
	{
		trace('Error ($errorCode: $message)');
	}

	private static function onDisconnected(errorCode:Int, message:cpp.ConstCharStar):Void
	{
		trace('Disconnected ($errorCode: $message)');
	}

	public static function initialize()
	{
		discordHandlers = new DiscordEventHandlers();
		discordHandlers.ready = cpp.Function.fromStaticFunction(onReady);
		discordHandlers.disconnected = cpp.Function.fromStaticFunction(onDisconnected);
		discordHandlers.errored = cpp.Function.fromStaticFunction(onError);
		Discord.Initialize(clientID, cpp.RawPointer.addressOf(discordHandlers), true, null);

		if(!isInitialized)trace("Client initialized");
		
		if (__thread == null)
		{
			__thread = Thread.create(() ->
			{
				while (true)
				{
					if (isInitialized)
					{
						#if DISCORD_DISABLE_IO_THREAD
						Discord.UpdateConnection();
						#end
						Discord.RunCallbacks();
					}

					// Wait 1 second until the next loop...
					Sys.sleep(1.0);
				}
			});
		}
		isInitialized = true;
	}

	public static function changePresence(details:String = 'In the Menus', ?state:String, ?smallImageKey:String, ?hasStartTimestamp:Bool, ?endTimestamp:Float, largeImageKey:String = 'icon')
	{
		var startTimestamp:Float = 0;
		if (hasStartTimestamp) startTimestamp = Date.now().getTime();
		if (endTimestamp > 0) endTimestamp = startTimestamp + endTimestamp;

		presence.state = state;
		presence.details = details;
		presence.smallImageKey = smallImageKey;
		presence.largeImageKey = largeImageKey;
		presence.largeImageText = "Fighting Engine Version: 0.4";
		presence.type = DiscordActivityType_Playing; // Default to Playing
		
		presence.startTimestamp = Std.int(startTimestamp / 1000);
		presence.endTimestamp = Std.int(endTimestamp / 1000);
		updatePresence();

		//trace('Discord RPC Updated. Arguments: $details, $state, $smallImageKey, $hasStartTimestamp, $endTimestamp, $largeImageKey');
	}

	public static function updatePresence()
	{
		if (isInitialized)
			Discord.UpdatePresence(cpp.RawConstPointer.addressOf(presence));
	}
	
	inline public static function resetClientID()
	{
		clientID = _defaultID;
	}

	private static function set_clientID(newID:String)
	{
		var change:Bool = (clientID != newID);
		clientID = newID;

		if(change && isInitialized)
		{
			shutdown();
			initialize();
			updatePresence();
		}
		return newID;
	}

	#if MODS_ALLOWED
	public static function loadModRPC()
	{
		var pack:Dynamic = Mods.getPack();
		if(pack != null && pack.discordRPC != null && pack.discordRPC != clientID)
		{
			clientID = pack.discordRPC;
			//trace('Changing clientID! $clientID, $_defaultID');
		}
	}
	#end

	#if LUA_ALLOWED
	public static function addLuaCallbacks(lua:State)
	{
		Lua_helper.add_callback(lua, "changeDiscordPresence", function(details:String = 'In the Menus', ?state:String, ?smallImageKey:String, ?hasStartTimestamp:Bool, ?endTimestamp:Float, largeImageKey:String = 'icon') {
			changePresence(details, state, smallImageKey, hasStartTimestamp, endTimestamp, largeImageKey);
		});
		
		Lua_helper.add_callback(lua, "changeDiscordClientID", function(?newID:String) {
			if(newID == null) newID = _defaultID;
			clientID = newID;
		});
		
		Lua_helper.add_callback(lua, "setDiscordActivityType", function(type:Int = 0) {
			if (isInitialized) {
				presence.type = type;
				updatePresence();
			}
		});
	}
	#end
}
#end