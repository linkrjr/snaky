function _init()

	poke(0x5f2e,1)
	pal(12,129,1)
	pal(13,131,1)
	pal(14,138,1)
	pal(15,139,1)

	snake_growth_speed=5

	init_snake()
	init_dot()
	init_score()

	game_state="game"
end

function _update()
	if game_state == "game" then
		update_dot()
		update_snake()
	elseif game_state == "over" then
		update_over()
	end
end

function _draw()
	cls()
	map()

	if game_state == "game" then
		draw_snake()
		draw_dot()
	elseif game_state == "over" then
		draw_over()
	end
	draw_score()
end

function reset_game()
	init_snake()
	init_dot()
	game_state="game"
end
