/// PaperDollComponent — layered sprite system for characters
/// Stacks: Base Body → Armor → Helm → Weapon
/// All layers share the same (x,y) position and animation state.
library;

import 'package:flame/components.dart';
import 'package:flame/sprite.dart';

/// Defines what animation rows exist in the sprite sheet
enum CharacterAnimation { idleDown, idleUp, idleLeft, idleRight,
  walkDown, walkUp, walkLeft, walkRight,
  attackDown, attackUp, attackLeft, attackRight,
  hit, dead }

/// A single equipment layer on top of the base body
class EquipmentLayer extends SpriteAnimationComponent {
  String slot;
  String? imagePath;

  EquipmentLayer({required this.slot, this.imagePath})
      : super(size: Vector2(64, 64), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    if (imagePath != null) {
      await _loadAnimation(imagePath!);
    } else {
      // invisible placeholder
      opacity = 0;
    }
  }

  Future<void> swapEquipment(String? newImagePath) async {
    imagePath = newImagePath;
    if (newImagePath == null) {
      opacity = 0;
    } else {
      opacity = 1;
      await _loadAnimation(newImagePath);
    }
  }

  Future<void> _loadAnimation(String path) async {
    final sheet = await gameRef.images.load(path);
    final spriteSheet = SpriteSheet(
      image: sheet,
      srcSize: Vector2(32, 32),
    );
    animation = spriteSheet.createAnimation(row: 0, stepTime: 0.15);
  }
}

/// The full paper-doll character: base + all equipment layers
class PaperDollComponent extends PositionComponent {
  final String raceCode;
  final int frameWidth;
  final int frameHeight;

  late SpriteAnimationComponent _base;
  late SpriteAnimationComponent _armor;
  late SpriteAnimationComponent _helm;
  late SpriteAnimationComponent _weapon;

  CharacterAnimation _currentAnim = CharacterAnimation.idleDown;
  CharacterAnimation get currentAnimation => _currentAnim;

  // Mapping anim enum → sprite sheet row
  static const Map<CharacterAnimation, int> _animRow = {
    CharacterAnimation.idleDown:    0,
    CharacterAnimation.idleLeft:    1,
    CharacterAnimation.idleRight:   2,
    CharacterAnimation.idleUp:      3,
    CharacterAnimation.walkDown:    4,
    CharacterAnimation.walkLeft:    5,
    CharacterAnimation.walkRight:   6,
    CharacterAnimation.walkUp:      7,
    CharacterAnimation.attackDown:  8,
    CharacterAnimation.attackLeft:  9,
    CharacterAnimation.attackRight: 10,
    CharacterAnimation.attackUp:    11,
    CharacterAnimation.hit:         12,
    CharacterAnimation.dead:        13,
  };

  static const Map<CharacterAnimation, int> _animFrameCount = {
    CharacterAnimation.idleDown:    2,
    CharacterAnimation.idleLeft:    2,
    CharacterAnimation.idleRight:   2,
    CharacterAnimation.idleUp:      2,
    CharacterAnimation.walkDown:    6,
    CharacterAnimation.walkLeft:    6,
    CharacterAnimation.walkRight:   6,
    CharacterAnimation.walkUp:      6,
    CharacterAnimation.attackDown:  4,
    CharacterAnimation.attackLeft:  4,
    CharacterAnimation.attackRight: 4,
    CharacterAnimation.attackUp:    4,
    CharacterAnimation.hit:         2,
    CharacterAnimation.dead:        2,
  };

  PaperDollComponent({
    required this.raceCode,
    this.frameWidth = 32,
    this.frameHeight = 32,
    super.position,
  }) : super(size: Vector2(64, 64), anchor: Anchor.center);

  @override
  Future<void> onLoad() async {
    final baseImagePath = 'sprites/${raceCode.toLowerCase()}/base_idle.png';

    final image = await gameRef.images.load(baseImagePath);
    final spriteSheet = SpriteSheet(
      image: image,
      srcSize: Vector2(frameWidth.toDouble(), frameHeight.toDouble()),
    );

    _base = SpriteAnimationComponent(
      animation: spriteSheet.createAnimation(row: 0, stepTime: 0.3),
      size: Vector2(64, 64),
      anchor: Anchor.center,
    );

    _armor = SpriteAnimationComponent(
      animation: spriteSheet.createAnimation(row: 0, stepTime: 0.3),
      size: Vector2(64, 64),
      anchor: Anchor.center,
    )..opacity = 0;

    _helm = SpriteAnimationComponent(
      animation: spriteSheet.createAnimation(row: 0, stepTime: 0.3),
      size: Vector2(64, 64),
      anchor: Anchor.center,
    )..opacity = 0;

    _weapon = SpriteAnimationComponent(
      animation: spriteSheet.createAnimation(row: 0, stepTime: 0.3),
      size: Vector2(64, 64),
      anchor: Anchor.center,
    )..opacity = 0;

    await addAll([_base, _armor, _helm, _weapon]);
  }

  /// Change the animation (walk, attack, idle, etc.)
  void playAnimation(CharacterAnimation anim) {
    if (_currentAnim == anim) return;
    _currentAnim = anim;
    // In a real project you'd reload the sprite sheet row here.
    // For now we just track state — swap image data as assets are added.
  }

  /// Update equipment layer
  Future<void> setEquipment(String slot, String? imagePath) async {
    switch (slot) {
      case 'body':
        imagePath != null ? _armor.opacity = 1 : _armor.opacity = 0;
        break;
      case 'head':
        imagePath != null ? _helm.opacity = 1 : _helm.opacity = 0;
        break;
      case 'weapon':
        imagePath != null ? _weapon.opacity = 1 : _weapon.opacity = 0;
        break;
    }
  }

  void setDirection(Vector2 velocity) {
    if (velocity == Vector2.zero()) {
      switch (_currentAnim) {
        case CharacterAnimation.walkDown:  playAnimation(CharacterAnimation.idleDown);  break;
        case CharacterAnimation.walkUp:    playAnimation(CharacterAnimation.idleUp);    break;
        case CharacterAnimation.walkLeft:  playAnimation(CharacterAnimation.idleLeft);  break;
        case CharacterAnimation.walkRight: playAnimation(CharacterAnimation.idleRight); break;
        default: break;
      }
      return;
    }
    if (velocity.x.abs() > velocity.y.abs()) {
      playAnimation(velocity.x > 0
          ? CharacterAnimation.walkRight
          : CharacterAnimation.walkLeft);
    } else {
      playAnimation(velocity.y > 0
          ? CharacterAnimation.walkDown
          : CharacterAnimation.walkUp);
    }
  }
}
