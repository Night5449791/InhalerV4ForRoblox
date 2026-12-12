-- Type definitions for Inhaler (Vape fork) scripts.
-- Luau LSP reads *.d.luau files automatically; no .luaurc change needed.
-- These are declarations only. Do not require this file at runtime.

-- ============================================================
-- Shared API surface
-- ============================================================

export type OptionProps = {
	Name: string,
	Default: any?,
	Min: number?,
	Max: number?,
	Suffix: ((value: number) -> string)?,
	Tooltip: string?,
	Function: ((value: any) -> ())?,
	DoubleClick: boolean?,
	Locked: boolean?,
	Visible: boolean?,
	[string]: any,
}

export type Toggle = {
	Name: string,
	Enabled: boolean,
	Toggle: (self: Toggle) -> (),
	[string]: any,
}

export type Slider = {
	Name: string,
	Value: number,
	Default: number,
	SetValue: (self: Slider, value: number, isClick: boolean?) -> (),
	[string]: any,
}

export type TwoSlider = {
	Name: string,
	ValueMin: number,
	ValueMax: number,
	Min: number,
	Max: number,
	SetValue: (self: TwoSlider, min: number, max: number) -> (),
	[string]: any,
}

export type Dropdown = {
	Name: string,
	Value: string,
	List: { string },
	Change: (self: Dropdown, list: { string }) -> (),
	[string]: any,
}

export type TextBox = {
	Name: string,
	Value: string,
	SetValue: (self: TextBox, value: string) -> (),
	[string]: any,
}

export type TextList = {
	Name: string,
	List: { string },
	ListEnabled: { string },
	Toggle: (self: TextList) -> (),
	[string]: any,
}

export type ColorSlider = {
	Name: string,
	Hue: number,
	Sat: number,
	Value: number,
	Opacity: number,
	Rainbow: boolean,
	Color: (self: ColorSlider, hue: number, sat: number, val: number, isRainbow: boolean?) -> (),
	SetValue: (self: ColorSlider, hue: number, sat: number, val: number, opacity: number) -> (),
	[string]: any,
}

export type Bind = {
	Name: string,
	Keys: { string },
	Mobile: boolean,
	Hold: boolean,
	SetBind: (self: Bind, keys: { string }, mouse: boolean?) -> (),
	[string]: any,
}

export type Button = {
	Name: string,
	Click: (self: Button) -> (),
	[string]: any,
}

export type Divider = {
	Name: string?,
	[string]: any,
}

export type Targets = {
	Name: string,
	Players: boolean,
	NPCs: boolean,
	Walls: boolean,
	Options: { [string]: any },
	[string]: any,
}

export type ModuleProps = {
	Name: string,
	Function: ((self: Module, callback: boolean) -> ())?,
	Tooltip: string?,
	ExtraText: string?,
	Dev: boolean?,
	Visible: boolean?,
}

export type Module = {
	Name: string,
	Enabled: boolean,
	Visible: boolean,
	ExtraText: string?,
	Object: Instance?,
	Options: { [string]: any },
	Toggle: (self: Module, callback: boolean?) -> (),
	Clean: (self: Module, object: any) -> (),
	CreateToggle: (self: Module, props: OptionProps) -> Toggle,
	CreateSlider: (self: Module, props: OptionProps) -> Slider,
	CreateRangeSlider: (self: Module, props: OptionProps) -> TwoSlider,
	CreateTwoSlider: (self: Module, props: OptionProps) -> TwoSlider,
	CreateDropdown: (self: Module, props: OptionProps) -> Dropdown,
	CreateTextBox: (self: Module, props: OptionProps) -> TextBox,
	CreateTextList: (self: Module, props: OptionProps) -> TextList,
	CreateColorSlider: (self: Module, props: OptionProps) -> ColorSlider,
	CreateBind: (self: Module, props: OptionProps) -> Bind,
	CreateButton: (self: Module, props: OptionProps) -> Button,
	CreateDivider: (self: Module, props: OptionProps) -> Divider,
	CreateTargets: (self: Module, props: OptionProps) -> Targets,
	[string]: any,
}

export type Category = {
	Name: string,
	Modules: { [string]: Module },
	Options: { [string]: any },
	ExtraText: string?,
	CreateModule: (self: Category, props: ModuleProps) -> Module,
	CreateCategory: (self: Category, props: { Name: string, [string]: any }) -> Category,
	[string]: any,
}

-- ============================================================
-- Libraries
-- ============================================================

export type Entity = {
	Character: Model?,
	Humanoid: Humanoid?,
	RootPart: BasePart?,
	Head: BasePart?,
	Player: Player?,
	Health: number,
	MaxHealth: number,
	HipHeight: number,
	GroundPosition: Vector3,
	Name: string?,
	NPC: boolean?,
	Targetable: boolean?,
	TeamCheck: boolean?,
	TeamColor: Color3?,
	Team: Team?,
	Friend: boolean?,
	Target: boolean?,
	InVehicle: boolean?,
	SpawnTime: number?,
	Connections: { [string]: RBXScriptConnection }?,
	[string]: any,
}

export type EntityLibEvents = {
	LocalAdded: RBXScriptSignal<Entity>,
	LocalRemoved: RBXScriptSignal<Entity>,
	EntityAdded: RBXScriptSignal<Entity>,
	EntityRemoved: RBXScriptSignal<Entity>,
	EntityUpdated: RBXScriptSignal<Entity>,
	[string]: any,
}

export type EntityLib = {
	isAlive: boolean,
	character: Entity?,
	Running: boolean,
	List: { Entity },
	Events: EntityLibEvents,
	refresh: () -> (),
	start: () -> (),
	stop: () -> (),
	kill: () -> (),
	addEntity: (character: Instance, player: Player?, teamcheck: any?, spawntime: number?) -> Entity?,
	removeEntity: (character: Instance) -> (),
	addPlayer: (player: Player) -> Entity?,
	removePlayer: (player: Player) -> (),
	getEntity: (instance: Instance) -> Entity?,
	refreshEntity: (entity: Entity) -> (),
	EntityMouse: (settings: { [string]: any }) -> (BasePart?, { [string]: any }),
	EntityPosition: (settings: { [string]: any }) -> (Instance?, { [string]: any }),
	Wallcheck: (origin: Vector3, position: Vector3, ignore: { Instance }?) -> (Instance?),
	isVulnerable: (entity: Entity, attackCheck: boolean?, skipCheck: boolean?, teamBlacklist: { [string]: any }?) -> boolean,
	getEntityColor: (entity: Entity) -> Color3,
	targetCheck: (entity: Entity, wallcheck: boolean?, vischeck: boolean?) -> boolean,
	IgnoreObject: (object: Instance) -> (),
	[string]: any,
}

export type Whitelist = {
	localprio: number,
	loaded: boolean,
	textdata: string?,
	get: (self: Whitelist, player: Player) -> (number, boolean?, { string }?),
	getplayer: (self: Whitelist, name: string, player: Player?) -> Player?,
	sendMessage: (self: Whitelist, message: string, needResponse: boolean?) -> (),
	hook: (self: Whitelist) -> (),
	update: (self: Whitelist, first: boolean?) -> boolean?,
	isingame: (self: Whitelist, name: string) -> boolean?,
	[string]: any,
}

export type Prediction = {
	SolveTrajectory: (
		origin: Vector3,
		projectileSpeed: number,
		gravity: number,
		targetPos: Vector3,
		targetVelocity: Vector3,
		playerGravity: number?,
		playerHeight: number?,
		playerJump: boolean?,
		params: RaycastParams?
	) -> Vector3?,
	[string]: any,
}

export type SessionInfoItem = {
	Name: string,
	Value: any,
	Saved: boolean?,
	[string]: any,
}

export type SessionInfo = {
	Objects: { [string]: SessionInfoItem },
	AddItem: (self: SessionInfo, name: string, startValue: any?, func: ((value: any) -> ())?, saved: boolean?) -> SessionInfoItem,
	[string]: any,
}

export type ColorLib = {
	Dark: (color: Color3, percentage: number) -> Color3,
	Light: (color: Color3, percentage: number) -> Color3,
	[string]: any,
}

export type TweenLib = {
	Tween: (self: TweenLib, object: Instance, info: TweenInfo, goal: { [string]: any }) -> Tween?,
	Cancel: (self: TweenLib, object: Instance) -> (),
	[string]: any,
}

export type Libraries = {
	entity: EntityLib,
	whitelist: Whitelist,
	prediction: Prediction,
	sessioninfo: SessionInfo,
	targetinfo: { [string]: any },
	uipallet: { [string]: any },
	tween: TweenLib,
	color: ColorLib,
	hash: { [string]: any },
	webhook: { [string]: any },
	auraanims: { [string]: any },
	getfontbounds: (text: string, size: number, font: Enum.Font) -> (Vector2, number),
	getvapeasset: (path: string) -> string,
	[string]: any,
}

-- ============================================================
-- Vape
-- ============================================================

export type Vape = {
	Categories: { [string]: Category },
	Modules: { [string]: Module },
	Libraries: Libraries,
	Place: number?,
	Loaded: boolean,
	ThreadFix: boolean,
	GUIColor: Color3?,
	ToggleNotifications: boolean?,
	SettingToggleNotifications: boolean?,
	RainbowMode: boolean?,
	RainbowSliders: { [string]: any },
	ActiveBinds: { [string]: any },
	HeldKeybinds: { [string]: any },
	Settings: { [string]: any },
	Profile: string?,
	Windows: { [string]: any },
	Overlays: { [string]: any },
	CurrentTooltip: string?,
	CreateNotification: (self: Vape, title: string, text: string, duration: number?, notificationType: ('info' | 'warning' | 'error')?) -> (),
	CreateCategory: (self: Vape, props: { Name: string, [string]: any }) -> Category,
	CreateCategoryList: (self: Vape, props: { [string]: any }) -> any,
	CreateOverlay: (self: Vape, props: { [string]: any }) -> any,
	Remove: (self: Vape, name: string) -> (),
	Clean: (self: Vape, object: any) -> (),
	Save: (self: Vape) -> (),
	Load: (self: Vape) -> (),
	SaveOptions: (self: Vape) -> (),
	LoadOptions: (self: Vape) -> (),
	UpdateGUI: (self: Vape) -> (),
	UpdateTextGUI: (self: Vape) -> (),
	Uninject: (self: Vape) -> (),
	BlurCheck: (self: Vape) -> (),
	[string]: any,
}

declare shared: { vape: Vape, [string]: any }

-- ============================================================
-- Executor globals
-- ============================================================

export type RequestOptions = {
	Url: string,
	Method: ('GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE' | 'HEAD')?,
	Headers: { [string]: string }?,
	Body: string?,
}

export type RequestResponse = {
	Success: boolean?,
	StatusCode: number,
	StatusMessage: string?,
	Headers: { [string]: string },
	Body: string,
}

export type ExecConnection = {
	Function: ((...any) -> ...any)?,
	Disconnect: (self: ExecConnection) -> (),
	Enabled: boolean?,
	[string]: any,
}

declare function isfile(path: string): boolean
declare function isfolder(path: string): boolean
declare function makefolder(path: string): ()
declare function delfile(path: string): ()
declare function delfolder(path: string): ()
declare function listfiles(path: string): { string }
declare function readfile(path: string): string
declare function writefile(path: string, contents: string): ()
declare function appendfile(path: string, contents: string): ()
declare function getcustomasset(path: string): string
declare function getgenv(): { [string]: any }
declare function getgc(includeTables: boolean?): { any }
declare function getconnections(signal: RBXScriptSignal): { ExecConnection }
declare function firesignal(signal: RBXScriptSignal, ...: any): ()
declare function hookfunction(target: (...any) -> ...any, replacement: (...any) -> ...any): (...any) -> ...any
declare function restorefunction(target: (...any) -> ...any): ()
declare function clonefunction(target: (...any) -> ...any): (...any) -> ...any
declare function newcclosure(target: (...any) -> ...any): (...any) -> ...any
declare function islclosure(target: (...any) -> ...any): boolean
declare function checkcaller(): boolean
declare function hookmetamethod(target: any, method: string, hook: (...any) -> ...any): (...any) -> ...any
declare function getnamecallmethod(): string?
declare function setnamecallmethod(method: string): ()
declare function sethiddenproperty(target: Instance, property: string, value: any): boolean
declare function gethiddenproperty(target: Instance, property: string): any
declare function getthreadidentity(): number
declare function setthreadidentity(identity: number): ()
declare function queue_on_teleport(script: string): ()
declare function setclipboard(text: string): ()
declare function getscriptclosure(script: Instance): ((...any) -> ...any)?
declare function decompile(script: Instance): string?
declare function firetouchinterest(part: BasePart, other: BasePart, toggle: boolean): ()
declare function fireclickdetector(detector: Instance, distance: number?): ()
declare function identifyexecutor(): (string, string)
declare function request(options: RequestOptions): RequestResponse
