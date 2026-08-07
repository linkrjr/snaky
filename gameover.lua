-- game over

local game_over="game over"
local play_again="press ❎ to play again"

function update_over()
	if btn(❎) then
		reset_game()
	end
end

function draw_over()
	print(game_over,hcenter(game_over),vcenter(),0)
	print(play_again,hcenter(play_again),vcenter()+10,0)
end
