package states;

import flixel.input.keyboard.FlxKey;
import flixel.input.gamepad.FlxGamepad;
import states.FlashingState;
import states.MainMenuState;

class InitialState extends MusicBeatState {
    public static var muteKeys:Array<FlxKey> = [];
    public static var volumeDownKeys:Array<FlxKey> = [];
    public static var volumeUpKeys:Array<FlxKey> = [];

    override function create() {
        // shit to make it work
        Paths.clearStoredMemory();
        ClientPrefs.loadPrefs();
        Language.reloadPhrases();

        super.create();

        if(FlxG.save.data.flashing == null && !FlashingState.leftState) {
            FlxTransitionableState.skipNextTransIn = true;
            FlxTransitionableState.skipNextTransOut = true;
            MusicBeatState.switchState(new FlashingState());
        }
        
        try {
            trace("Initiating the game..");
            
            // Add delay to ensure everything initializes
            new FlxTimer().start(0.5, function(_) {
                Paths.clearUnusedMemory();
                // Paths.clearStoredMemory(); -- Idk why but this causes crashes

                ClientPrefs.loadPrefs();
                persistentUpdate = true;

                if(FlxG.save.data.flashing == null && !FlashingState.leftState) {
                    MusicBeatState.switchState(new FlashingState());
                    if (ClientPrefs.data.showFPS) ClientPrefs.data.showFPS = false;
                } else {
                    FlxG.sound.playMusic(Paths.music('freakyMenu'), 0);
                    MusicBeatState.switchState(new MainMenuState());
                }
            });
        } catch(e:Dynamic) {
            trace('Initialization failed: $e');
        }

        super.create();
    }
}