# Fully Rojo Managed Roblox Game Repository Template

## Summary
This is a template for a fully rojo managed Roblox game project made by me, Dave Nurkkala. It's an opinionated template with a lot of things set up that I find myself using in nearly every project I work on. That being said, you probably won't need everything, and you can rip out what you don't end up using. I just felt like it'd be easier to have it and not need it than need it and not have it. It is intended to be used in [Microsoft Visual Studio Code](https://code.visualstudio.com/) and I can't guarantee any good behavior from it in another IDE.

## Setup
First, install all of the recommended extensions.

Second, install [Rokit](https://github.com/rojo-rbx/rokit) to your workstation. Rokit is a modern, better-maintained toolchain management alternative to Foreman or Aftman. Once installed, run:
```
rokit install
```

Set up lune:
```
lune setup
```
After this, it's recommended to restart your IDE.

Next, run:
```
lune run update-packages
```
This will install and update the packages needed for this project to function out-of-the-box. Check out the `wally.toml` for the list of packages.

To build the project, run:
```
lune run build
```
This will build the project into `game.rbxl` and open it for you. This script accepts one of three arguments:
- `local`: Builds the project and opens it
- `saved`: Builds the project, saves it to Roblox (not publishes), and opens Roblox Studio connected to the live version that was just saved.
- `published`: Does what `saved` does, but publishes the project, meaning that it affects the live game.

The `saved` and `published` option requires there to be a `build.toml` file at the top level of the repository. A correct `build.toml` file has three keys: `placeId`, `gameId`, and `apiKey`. This file will be ignored by git as publishing an API key to a repository is a bad security practice. By default, `build` will attempt to run as `saved`. If it runs as `saved` or `published`, but can't find a `build.toml` file, it will warn you of this and then run as `local` instead.

Once you've built, you can use Rojo to sync as normal. When iterating on things such as models or non-React UI, you may want to close Roblox Studio and rebuild. This isn't meant to be a tutorial on how to do fully Rojo-managed development, though -- just a handy (opinionated) repository for starting projects in that paradigm.

## Features Overview
This is not an exhaustive list of what's in this repository. Recommend exploring on your own to get a feeling for the bells and whistles.

### Services and Clients
This is a single-entry-point repository, and that entry point is handled by Services (on the server) and Clients (on the Client). They can be found in `src/Server/Services` and `src/Shared/Clients` respectively. These are sorted by priority (higher priority goes sooner) and have `InitializeBlocking` called on them. Once `InitializeBlocking` has been called on each service or client, `Start` is called on each of them as a new coroutine.

### Components by sleitnick
This project ships with sleitnick's [Component](https://sleitnick.github.io/RbxUtil/api/Component/) library (as well as others such as Trove and Comm). Components are a cool way to organize a game. In this project, there's a `ComponentService` and `ComponentClient` which initialize all of the component files found in `src/Server/Components` and `src/Shared/Components` respectively.

### Lyra
For data persistence, this project uses Paradoxum Games' [Lyra](https://github.com/paradoxum-games/lyra). As a wrapper around it, `DataService` is provided with some functions for easier use. It also automatically loads and unloads player data and serves as the container for Lyra configuration such as the template, schema, and migrations for your main player store.

### Cmdr
[Cmdr](https://github.com/evaera/Cmdr) is my favorite way to do debugging, QA, and even in-game administration or moderation. This project has Cmdr already set up using F2 as the hotkey. In addition to the default commands (such as the ever-useful `blink`), it also has `nuke-data`, which allows you to reset your player data when in Studio.

### Leaderboards
A simple batching/caching leaderboard system is provided in [LeaderboardService](src/Server/Services/LeaderboardService.luau). Read the comments in the file for an overview.

### Products
Making developer products work can be tedious, but this project uses [ProductService](src/Server/Services/ProductService.luau), [ProductDefs](src/Shared/Defs/ProductDefs.luau), and [DeveloperProductHandlers](src/Server/DeveloperProductHandlers) to make it a bit easier. Essentially, setting up a product definition (hence `ProductDefs`) and a handler with a name matching the def's id will cause that handler to be called whenever the player buys the product. You can also define an in-line handler if that's convenient, or direct a product at a specific handler with specific added arguments. Check [ProductDefs](src/Shared/Defs/ProductDefs.luau) for more information.

### React
React is one of the packages by default because, at least for me, it speeds up UI development and makes it less insufferable. There's a few basic components there as well as a couple of more specialized ones that I find myself using more often such as a system for popups. Should be enough to kickstart a basic user interface without being overwhelming.

### EventStream
A handy pattern sometimes for distributing information around a codebase, the [EventStream](src/Shared/EventStream.luau) module allows you to `Subscribe` to certain types of events and then `Broadcast` occurrences of that event. Helpful for things like tutorials and onboarding funnels, quest systems, or just triggering certain stuff happening after certain other stuff. Straightforward if imprecise.

### Miscellaneous Stuff
There are a few things you can find in `src/Shared/Util` that I think are pretty handy:
- [Timeline](src/Shared/Util/Timeline.luau) lets you run a thing for a duration with an alpha that scales from 0 to 1 over the course of the duration, and returns a promise that resolves when the timeline ends.
- [SimpleClock](src/Shared/Util/SimpleClock.luau) lets you run a function at a given interval. The function is provided with the accurate delta time since the last tick of the clock, and if the function returns `true` the clock will stop. The function as a whole also returns a stopping function, which is useful for situations like `trove:Add(SimpleClock(...))` and the like (when the trove cleans, the clock will stop).
- [Throttle](src/Shared/Util/Throttle.luau) which lets you define a maximum interval for a given callback so you can just slam that call without worrying that it'll go faster than your given interval.
- Various promise functions such as `PromisedCharacter` or `PromisedPrimaryPart` which accept relevant data and return a promise that resolves with the thing you want.
- [CreateEffectPart](src/Shared/Util/CreateEffectPart.luau) because no one wants to type out `part.Anchored = true`, `part.CanCollide = false` over and over again.
- [ObserveAny](src/Shared/Util/ObserveAny.luau) lets you decently quickly use a `React.useEffect`-style observer pattern (call a handler on a signal or set of signals which can return a "cleanup" function).
- [Stat](src/Shared/Classes/Stat.luau) (can't think of a better name for it) is an RPG-style stat which holds a base value and apply simple modifiers to it. Does a lot of heavy lifting but is not a universal solution in the problem space. Also comes with a handy `Observe` function!
- [Make](src/Shared/Util/Make.luau) is a React-inspired instance building tool. It's reminiscent of the old "create" function that was floating around on Roblox some time ago. Pass a class name (or existing object), props, and a list of children (which will likely also be calls to `Make`). The `Parent` prop is specially cased to always occur last so as to increase efficiency.

## Lune for Automation
This repository ships with Lune and I occasionally write Lune scripts to help with automation tasks. Remember any of these can be run with `lune run` from the terminal of Visual Studio Code. The scripts I've implemented and document are as follows:

- `build BuildType`. Described above. Builds the game and potentially publishes it for you.
- `update-packages`. Installs and exports types for all of your wally packages, then regenerates the Rojo sourcemap.
- `create-service-pair ServiceName`. Creates `ServiceNameService.luau` and `ServiceNameClient.luau` in the appropriate locations and opens them both in code.

## Questions or Suggestions
You can open an issue or contact me in the Discord. You can make pull requests if you want, and I'll consider adding it. I don't know how committed I am to maintaining this, but it's something I plan to use for myself and decided to take the extra step to make it available for the studio, so it'll probably stick around. I just wanted to accelerate my project ramp up time, and this is the result.