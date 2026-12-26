package funkin.play.notes;

import flixel.input.keyboard.FlxKey;
import funkin.data.song.SongData.SongEventData;
import funkin.data.song.SongData.SongNoteData;
import funkin.save.Save;

/**
 * Songs with more (or fewer) than four keys.
 *
 * Every kind of arrow has its own number, which stays the same however many keys a song has:
 * 0 to 3 are the normal left, down, up and right, 4 is the middle one, and 5 to 8 are the second left, down, up and right.
 * A key count only says which of those arrows are on the screen, and in what order.
 *
 * In a chart, 0 to 3 are still the player's normal notes and 4 to 7 the opponent's, so normal charts didn't change.
 * The player's extra notes are 8 to 12 and the opponent's are 13 to 17.
 */
class KeyLayout
{
  /** How many keys normal songs have. **/
  public static final NORMAL:Int = 4;

  /** How many different arrows there are. **/
  public static final TOTAL:Int = 9;

  /** The highest number a note can have in a chart, plus one. **/
  public static final DATA_TOTAL:Int = TOTAL * 2;

  public static final MIDDLE:Int = 4;
  public static final EVENT_ID:String = 'SetKeyCount';

  static final ORDERS:Map<Int, Array<Int>> = [
    4 => [0, 1, 2, 3],
    5 => [0, 1, 4, 2, 3],
    6 => [0, 2, 3, 5, 1, 8],
    7 => [0, 2, 3, 4, 5, 1, 8],
    8 => [0, 1, 2, 3, 5, 6, 7, 8],
    9 => [0, 1, 2, 3, 4, 5, 6, 7, 8]
  ];

  /** How much space each arrow gets, compared to a normal song. **/
  static final SCALES:Map<Int, Float> = [4 => 1.0, 5 => 0.89, 6 => 0.78, 7 => 0.68, 8 => 0.6, 9 => 0.535];

  static final DEFAULT_KEYS:Map<Int, Array<FlxKey>> = [
    5 => [D, F, SPACE, J, K],
    6 => [S, D, F, J, K, L],
    7 => [S, D, F, SPACE, J, K, L],
    8 => [A, S, D, F, H, J, K, L],
    9 => [A, S, D, F, SPACE, H, J, K, L]
  ];

  /** Where the players' own keys are saved. **/
  static final SAVE_ID:String = 'sylen-edition';

  public static function clampCount(count:Int):Int
  {
    return count < 4 ? 4 : (count > TOTAL ? TOTAL : count);
  }

  /** The arrows of a key count, from left to right. **/
  public static function order(count:Int):Array<Int>
  {
    return ORDERS.get(clampCount(count)) ?? [0, 1, 2, 3];
  }

  public static function scale(count:Int):Float
  {
    return SCALES.get(clampCount(count)) ?? 1.0;
  }

  /** Which place an arrow has, from the left. -1 if this key count doesn't have it. **/
  public static function place(count:Int, direction:Int):Int
  {
    return order(count).indexOf(direction);
  }

  // ----- Notes in a chart -----

  /** Which arrow a note belongs to, from 0 to 8. **/
  public static inline function directionOf(data:Int):Int
  {
    return data < 8 ? data % 4 : (data < DATA_TOTAL ? (data - 8) % 5 + 4 : data % 4);
  }

  /** 0 for the player, 1 for the opponent, 2 for anything else. **/
  public static inline function sideOf(data:Int):Int
  {
    return data < 4 ? 0 : (data < 8 ? 1 : (data < 13 ? 0 : (data < DATA_TOTAL ? 1 : 2)));
  }

  public static inline function dataOf(side:Int, direction:Int):Int
  {
    return direction < 4 ? side * 4 + direction : 8 + side * 5 + direction - 4;
  }

  /** The normal arrow (left, down, up or right) that an arrow is like. The middle one is like up. **/
  public static inline function baseOf(direction:Int):Int
  {
    return direction < 4 ? direction : (direction == 4 ? 2 : direction - 5);
  }

  /** Moves a note to an arrow that exists with this many keys, if its own doesn't. **/
  public static function fit(data:Int, count:Int):Int
  {
    var side = sideOf(data);
    var direction = directionOf(data);
    if (side > 1 || place(count, direction) >= 0) return data;
    var arrows = order(count);
    var base = arrows.indexOf(baseOf(direction));
    return dataOf(side, base >= 0 ? arrows[base] : arrows[direction % arrows.length]);
  }

  /** The same note on the other end of its side. **/
  public static function mirror(data:Int, count:Int):Int
  {
    var arrows = order(count);
    var spot = arrows.indexOf(directionOf(data));
    if (spot < 0 || sideOf(data) > 1) return data;
    return dataOf(sideOf(data), arrows[arrows.length - 1 - spot]);
  }

  // ----- Changing the number of keys during a song -----

  /** Reads the key counts of a song from its events. The first one always starts at the beginning. **/
  public static function readChanges(events:Null<Array<SongEventData>>):Array<KeyChange>
  {
    var changes:Array<KeyChange> = [];
    if (events != null)
    {
      for (event in events)
      {
        if (event == null || event.eventKind != EVENT_ID) continue;
        changes.push({
          time: event.time,
          count: clampCount(event.getInt('keys') ?? NORMAL),
          glide: Math.max(0, event.getFloat('glide') ?? KeyLayout.DEFAULT_GLIDE)
        });
      }
    }
    changes.sort((a, b) -> a.time < b.time ? -1 : (a.time > b.time ? 1 : 0));

    // A change right at the start is not a change, but how the song begins.
    var first:KeyChange = {time: Math.NEGATIVE_INFINITY, count: NORMAL, glide: 0.0};
    while (changes.length > 0 && changes[0].time <= 1)
    {
      first.count = changes[0].count;
      changes.shift();
    }

    var result = [first];
    for (change in changes)
    {
      if (change.count != result[result.length - 1].count) result.push(change);
    }
    return result;
  }

  public static final DEFAULT_GLIDE:Float = 0.25;

  /** The number of the last change before (or right at) this moment. **/
  public static function indexAt(changes:Array<KeyChange>, time:Float):Int
  {
    var index = changes.length - 1;
    // Rounded times can be a tiny bit too early.
    while (index > 0 && changes[index].time > time + 1) index--;
    return index;
  }

  public static function countAt(changes:Null<Array<KeyChange>>, time:Float):Int
  {
    if (changes == null || changes.length == 0) return NORMAL;
    return changes[indexAt(changes, time)].count;
  }

  public static function highestCount(changes:Array<KeyChange>):Int
  {
    var highest = NORMAL;
    for (change in changes)
    {
      if (change.count > highest) highest = change.count;
    }
    return highest;
  }

  // ----- The keys on the keyboard -----

  /** The keys of a key count from left to right. **/
  public static function getKeys(count:Int):Array<FlxKey>
  {
    var keys = getDefaultKeys(count);
    var saved:Dynamic = readSave();
    var own:Null<Array<Int>> = saved == null ? null : Reflect.field(saved, 'keys$count');
    if (own != null)
    {
      for (i in 0...keys.length)
      {
        if (i < own.length && own[i] > 0) keys[i] = own[i];
      }
    }
    return keys;
  }

  public static function getDefaultKeys(count:Int):Array<FlxKey>
  {
    return (DEFAULT_KEYS.get(count) ?? []).copy();
  }

  /** Changes one key. If another arrow already uses it, the two swap. **/
  public static function setKey(count:Int, spot:Int, key:Int):Void
  {
    var keys = getKeys(count);
    if (spot < 0 || spot >= keys.length || key <= 0) return;
    var other = keys.indexOf(key);
    if (other >= 0) keys[other] = keys[spot];
    keys[spot] = key;
    writeKeys(count, [for (one in keys) (one : Int)]);
  }

  public static function resetKeys(count:Int):Void
  {
    writeKeys(count, null);
  }

  /** What to write on a key, like "Space". **/
  public static function keyName(key:Int):String
  {
    var asKey:FlxKey = key;
    var name:String = asKey.toString();
    return switch (name)
    {
      case 'SEMICOLON': ';';
      case 'QUOTE': "'";
      case 'COMMA': ',';
      case 'PERIOD': '.';
      case 'SLASH': '/';
      case 'LBRACKET': '[';
      case 'RBRACKET': ']';
      case 'ONE': '1';
      case 'TWO': '2';
      case 'THREE': '3';
      case 'FOUR': '4';
      case 'FIVE': '5';
      case 'SIX': '6';
      case 'SEVEN': '7';
      case 'EIGHT': '8';
      case 'NINE': '9';
      case 'ZERO': '0';
      default: name.length <= 1 ? name : name.charAt(0) + name.substr(1).toLowerCase();
    }
  }

  static function readSave():Dynamic
  {
    var options:Dynamic = Save.instance.getModOptions(SAVE_ID);
    return options == null ? null : options.extraKeys;
  }

  static function writeKeys(count:Int, keys:Null<Array<Int>>):Void
  {
    var options:Dynamic = Save.instance.getModOptions(SAVE_ID);
    if (options == null) options = {};
    if (options.extraKeys == null) options.extraKeys = {};
    if (keys == null) Reflect.deleteField(options.extraKeys, 'keys$count');
    else
      Reflect.setField(options.extraKeys, 'keys$count', keys);
    Save.instance.setModOptions(SAVE_ID, options);
  }
}

typedef KeyChange =
{
  /** When the new notes start, in milliseconds. **/
  var time:Float;

  var count:Int;

  /** How long the arrows take to move, in seconds. They arrive exactly at `time`. **/
  var glide:Float;
};
