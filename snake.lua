-- snake

function snake_speed()
	return max(snake.spd,flr(#snake.parts/50))
end

function create_snake_part(x,y)
	return {
		x=x,
		y=y,
	}
end

function add_body_part()
	for i=0, snake_growth_speed do
	add(
		snake.parts,
		create_snake_part(snake.x,snake.y)
	)
	end
end

function init_snake()

	body={}
	for i=64,14,-2 do
		add(
			body,
			create_snake_part(64,i)
		)
	end

	snake={
		x=64,
		y=64,
		parts=body,
		dir="d", -- d=down,u=up,l=left,r=right
		w=2,
		h=2,
		clr=15,
		spd=1,
		sprite=51
	}
end

function update_snake()
	local prev_x=snake.x
	local prev_y=snake.y

	if (snake.dir=="r" and btn(⬅️)) or
				(snake.dir=="l" and btn(➡️)) or
				(snake.dir=="d" and btn(⬆️)) or
				(snake.dir=="u" and btn(⬇️)) then
		return
	end

	if btn(⬅️) then -- left
		snake.dir="l"
	elseif btn(➡️) then -- right
		snake.dir="r"
	elseif btn(⬆️) then	-- up
		snake.dir="u"
	elseif btn(⬇️) then	-- down
		snake.dir="d"
	end

	if snake.dir == "d" then -- down
		snake.y+=snake_speed()
		snake.sprite=51
	elseif snake.dir == "u" then	--	up
		snake.y-=snake_speed()
		snake.sprite=35
	elseif snake.dir == "l" then	--	left
		snake.x-=snake_speed()
		snake.sprite=36
	elseif snake.dir == "r" then	--	right
		snake.x+=snake_speed()
		snake.sprite=19
	end

	for i,p in pairs(snake.parts) do
		local x=p.x
		local y=p.y
		snake.parts[i] = create_snake_part(prev_x, prev_y)
		prev_x=x
		prev_y=y
	end

	if world_collision(snake,0) or
				body_collision() then
		game_state="over"
	end

	if dot_collision() then
		add_body_part()
		update_score()
		sfx(0)
		draw=true
	end

end

function draw_snake()
	-- draw snake head
	--[[
	rectfill(
		snake.x,
		snake.y,
		snake.x+snake.w,
		snake.y+snake.h,
		snake.clr
	)]]
	spr(snake.sprite,
		snake.x-2,
		snake.y-3
	)

	-- draw snake body/parts
	for i,part in pairs(snake.parts) do
		rectfill(
			part.x,
			part.y,
			part.x+snake.w,
			part.y+snake.h,
			snake.clr
		)
	end
end