local CoinAura
local coins = {}

CoinAura = vape.Categories.Utility:CreateModule({
	Name = 'CoinAura',
	Function = function(callback)
		if callback then
			CoinAura:Clean(collectionService:GetInstanceAddedSignal('ServerCoinPart'):Connect(function(coin)
				table.insert(coins, coin)
			end))

			CoinAura:Clean(collectionService:GetInstanceRemovedSignal('ServerCoinPart'):Connect(function(coin)
				local index = table.find(coins, coin)
				if index then
					table.remove(coins, index)
				end
			end))

			coins = collectionService:GetTagged('ServerCoinPart')
			repeat
				if entitylib.isAlive then
					local localPos = entitylib.character.RootPart.Position

					for _, coin in coins do
						if (localPos - coin.Position).Magnitude < 10 then
							firetouchinterest(coin, entitylib.character.RootPart, 1)
							firetouchinterest(coin, entitylib.character.RootPart, 0)
						end
					end
				end

				task.wait(0.05)
			until not CoinAura.Enabled
		else
			table.clear(coins)
		end
	end,
	Tooltip = 'Automatically pick up coins around you.'
})