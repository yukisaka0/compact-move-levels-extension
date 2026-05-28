local function CompactMoveLevels()
	local self = {}
	self.version = "1.0"
	self.name = "Compact Move Levels"
	self.author = "Yukisaka"
	self.description = "Shows the next upcoming move-up levels in the move header, color-coded."

	self.github = "yukisaka0/compact-move-levels-extension"
	self.url = string.format("https://github.com/%s", self.github)

	local MAX_LEVELS_LISTED = 5
	local MIN_LEVELS_TO_REPLACE = 2
	local TEAL_COLOR = 0xFF40C0C0

	local lastReplacement = nil

	local function upcomingLevels(pokemonID, currentLevel)
		if type(currentLevel) ~= "number" then return nil end
		if not (PokemonData and PokemonData.isValid and PokemonData.isValid(pokemonID)) then
			return nil
		end
		local pokemon = PokemonData.Pokemon and PokemonData.Pokemon[pokemonID]
		local movelvls = pokemon and pokemon.movelvls
		local versionedLevels = movelvls and GameSettings and movelvls[GameSettings.versiongroup]
		if type(versionedLevels) ~= "table" then return nil end

		local result = {}
		for _, lv in pairs(versionedLevels) do
			if lv > currentLevel then
				table.insert(result, lv)
			end
		end
		table.sort(result)
		return result
	end

	local function lowestLevelEvolution(pokemonID)
		if not (PokemonData and PokemonData.Pokemon) then return nil end
		local pokemon = PokemonData.Pokemon[pokemonID]
		if not pokemon then return nil end
		local evo = pokemon.evolution
		if type(evo) ~= "string" then return nil end
		return tonumber(evo)
	end

	local function shouldOverdraw()
		if not lastReplacement then return false end
		if Program == nil or Program.currentScreen ~= TrackerScreen then return false end
		if Battle and Battle.isViewingOwn == false then return false end
		return true
	end

	function self.startup()
		if type(Utils) ~= "table" or type(Utils.getMovesLearnedHeader) ~= "function" then
			return
		end

		local originalFn = Utils.getMovesLearnedHeader
		Utils.getMovesLearnedHeader = function(pokemonID, level)
			lastReplacement = nil

			if Battle and Battle.inBattleScreen and Battle.isViewingOwn == false
				and Battle.isWildEncounter == false then
				return originalFn(pokemonID, level)
			end

			local upcoming = upcomingLevels(pokemonID, level)
			if not upcoming or #upcoming < MIN_LEVELS_TO_REPLACE then
				return originalFn(pokemonID, level)
			end

			local listed = {}
			for i = 1, math.min(#upcoming, MAX_LEVELS_LISTED) do
				listed[i] = upcoming[i]
			end

			local parts = {}
			for i, lv in ipairs(listed) do
				parts[i] = tostring(lv)
			end
			local replacement = table.concat(parts, " ")

			local segmentOffsets = {}
			local prefix = ""
			for i, lv in ipairs(listed) do
				segmentOffsets[i] = (Utils.calcWordPixelLength and Utils.calcWordPixelLength(prefix)) or 0
				prefix = prefix .. tostring(lv)
				if i < #listed then
					prefix = prefix .. " "
				end
			end

			local totalWidth = (Utils.calcWordPixelLength and Utils.calcWordPixelLength(replacement)) or 0

			lastReplacement = {
				levels = listed,
				segmentOffsets = segmentOffsets,
				totalWidth = totalWidth,
				pokemonID = pokemonID,
				currentLevel = level,
			}

			return replacement, nil, nil
		end
	end

	function self.afterRedraw()
		if not shouldOverdraw() then return end
		local state = lastReplacement
		if not state then return end

		local headerStartX = Constants.SCREEN.WIDTH + 6 - 1
		local headerY = 81

		local bgColor = Theme.COLORS["Main background"]
		gui.drawRectangle(headerStartX, headerY, state.totalWidth + 1, 8, bgColor, bgColor)

		local evoLevel = lowestLevelEvolution(state.pokemonID)
		local firstIsYellow = (state.currentLevel + 1 == state.levels[1])
		local defaultColor = Theme.COLORS["Header text"] or Theme.COLORS["Default text"]
		local yellowColor = Theme.COLORS[Theme.headerHighlightKey or "Intermediate text"]
		local bgShadow = Utils.calcShadowColor and Utils.calcShadowColor(bgColor)

		for i, lv in ipairs(state.levels) do
			local color = defaultColor
			if i == 1 and firstIsYellow then
				color = yellowColor
			elseif evoLevel and lv > evoLevel then
				color = TEAL_COLOR
			end
			local x = headerStartX + (state.segmentOffsets[i] or 0)
			Drawing.drawText(x, headerY, tostring(lv), color, bgShadow)
		end
	end

	return self
end

return CompactMoveLevels
