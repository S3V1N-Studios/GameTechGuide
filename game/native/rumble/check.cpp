// Replay only the commands Godot read back in #524. SDL calls this process's
// virtual device, so there is no need to enumerate or open a physical pad.
#include <SDL3/SDL.h>
#include <cmath>
#include <iostream>
#include <utility>
#include <vector>

using Motors = std::pair<Uint16, Uint16>;
struct Receiver {
  std::vector<Motors> events;
  static bool SDLCALL receive(void *data, Uint16 low, Uint16 high) {
    static_cast<Receiver *>(data)->events.emplace_back(low, high);
    return true;
  }
};

static int check() {
  Receiver receiver;
  SDL_VirtualJoystickDesc desc;
  SDL_INIT_INTERFACE(&desc);
  desc.type = SDL_JOYSTICK_TYPE_GAMEPAD;
  desc.name = "Beacon Run test";
  desc.nbuttons = 2;
  desc.Rumble = Receiver::receive;
  desc.userdata = &receiver;
  const auto id = SDL_AttachVirtualJoystick(&desc);
  if (!id || !SDL_IsJoystickVirtual(id))
    return 1;
  SDL_Joystick *pad = SDL_OpenJoystick(id);
  if (!pad || SDL_GetJoystickID(pad) != id) {
    if (pad)
      SDL_CloseJoystick(pad);
    SDL_DetachVirtualJoystick(id);
    return 1;
  }
  // At 60 Hz the game requests 9 and 7 ticks. The callbacks confirm
  // delivery and channel order. No wall-clock timing is inferred.
  const int ticks[] = {40, 49, 57, 64};
  const int lengths[] = {150, 0, 117, 0};
  const std::vector<Motors> expected = {
      {34078, 22151}, {0, 0}, {17039, 11075}, {0, 0}};
  int tick, millis;
  double weak, strong;
  size_t count = 0;
  bool ok = true;
  while (std::cin >> tick >> weak >> strong >> millis) {
    if (count >= expected.size() || tick != ticks[count] ||
        millis != lengths[count] ||
        !(weak >= 0 && weak <= 1 && strong >= 0 && strong <= 1)) {
      ok = false;
      break;
    }
    if (!SDL_RumbleJoystick(pad, std::lround(strong * 65535),
                            std::lround(weak * 65535), millis)) {
      ok = false;
      break;
    }
    ++count;
  }
  ok = ok && count == 4 && std::cin.eof() && receiver.events == expected;
  SDL_CloseJoystick(pad);
  SDL_DetachVirtualJoystick(id);
  return ok ? 0 : 1;
}

int main() {
  if (!SDL_Init(SDL_INIT_JOYSTICK))
    return 1;
  const int result = check();
  if (result)
    std::cerr << "Unexpected virtual rumble events. " << SDL_GetError() << '\n';
  else
    std::cout << "SDL3 virtual controller received both motor strengths and "
                 "both stops.\n";
  SDL_Quit();
  return result;
}
