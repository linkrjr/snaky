-- collision

function body_collision()
	for _,p in pairs(snake.parts) do
		if (abs(snake.x-p.x) + abs(snake.y-p.y)) <= 0 then
			return true
		end
	end
	return false
end

function world_collision(o, f)
 local x1 = (o.x)/8
 local y1 = (o.y)/8
 local x2 = (o.x+o.w)/8
 local y2 = (o.y+o.h)/8

 local a = fget(mget(x1,y1),f)
 local b = fget(mget(x1,y2),f)
 local c = fget(mget(x2,y2),f)
 local d = fget(mget(x2,y1),f)

 return a or b or c or d
end

function dot_collision()
	return flr(sqrt(abs(snake.x-dot.x)^2 + abs(snake.y-dot.y)^2)) <= dot.hb.r
end
