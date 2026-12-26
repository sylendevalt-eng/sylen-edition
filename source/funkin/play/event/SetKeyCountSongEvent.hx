package funkin.play.event;

import funkin.data.song.SongData.SongEventData;
import funkin.data.event.SongEventSchema;
import funkin.data.event.SongEventSchema.SongEventFieldType;
import funkin.play.notes.KeyLayout;

/**
 * Sets how many keys each side has, from this moment on. Place one at the very start of a song to begin with that many.
 *
 * The strumlines read these events before the song starts (see `KeyLayout.readChanges`), because
 * the notes after a change are already on the screen before it happens. So nothing has to happen here.
 */
class SetKeyCountSongEvent extends SongEvent
{
  public function new()
  {
    super(KeyLayout.EVENT_ID, {
      processOldEvents: true
    });
  }

  override public function handleEvent(data:SongEventData):Void {}

  override public function getTitle():String
  {
    return 'Set Key Count';
  }

  override public function getEventSchema():SongEventSchema
  {
    return new SongEventSchema([
      {
        name: 'keys',
        title: 'Keys',
        defaultValue: 6,
        min: 4,
        max: 9,
        step: 1,
        type: SongEventFieldType.INTEGER,
        units: 'keys'
      },
      {
        name: 'glide',
        title: 'Move Time',
        defaultValue: KeyLayout.DEFAULT_GLIDE,
        min: 0,
        step: 0.05,
        type: SongEventFieldType.FLOAT,
        units: 'seconds'
      }
    ]);
  }
}
