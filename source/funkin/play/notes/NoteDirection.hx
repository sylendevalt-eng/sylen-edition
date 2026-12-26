package funkin.play.notes;

import flixel.util.FlxColor;

/**
 * The direction of a note.
 * This has implicit casting set up, so you can use this as an integer.
 */
enum abstract NoteDirection(Int) from Int to Int
{
  public var LEFT = 0;
  public var DOWN = 1;
  public var UP = 2;
  public var RIGHT = 3;
  // The extra arrows of songs with more than four keys, see `KeyLayout`.
  public var MIDDLE = 4;
  public var LEFT2 = 5;
  public var DOWN2 = 6;
  public var UP2 = 7;
  public var RIGHT2 = 8;

  /**
   * The normal arrow (left, down, up or right) this one is like.
   * Names always come from it, so characters, splashes and covers use the same animations for the extra arrows.
   */
  public var base(get, never):NoteDirection;

  public var name(get, never):String;
  public var nameUpper(get, never):String;
  public var color(get, never):FlxColor;
  public var colorName(get, never):String;

  @:from
  public static function fromInt(value:Int):NoteDirection
  {
    if (value > 3 && value < KeyLayout.TOTAL) return cast value;
    return switch (value % 4)
    {
      case 0:
        LEFT;
      case 1:
        DOWN;
      case 2:
        UP;
      case 3:
        RIGHT;
      default:
        LEFT;
    }
  }

  function get_base():NoteDirection
  {
    return cast KeyLayout.baseOf(this);
  }

  function get_name():String
  {
    return switch (base)
    {
      case LEFT:
        'left';
      case DOWN:
        'down';
      case UP:
        'up';
      case RIGHT:
        'right';
      default:
        'unknown';
    }
  }

  function get_nameUpper():String
  {
    return abstract.name.toUpperCase();
  }

  function get_color():FlxColor
  {
    return Constants.COLOR_NOTES[this] ?? Constants.COLOR_NOTES[KeyLayout.baseOf(this)];
  }

  function get_colorName():String
  {
    return switch (base)
    {
      case LEFT:
        'purple';
      case DOWN:
        'blue';
      case UP:
        'green';
      case RIGHT:
        'red';
      default:
        'unknown';
    }
  }

  public function toString():String
  {
    return abstract.name;
  }
}
