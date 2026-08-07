-- dot

function init_dot()
	local pos=gen_rnd_pos()
	dot={
		x=pos.x,
		y=pos.y,
		spr=1,
		hb={
			x=2,
			y=2,
			r=4,
		}
	}
	draw=true
end

function gen_rnd_pos()
	return {
		x=8+flr(rnd(100)),
		y=8+flr(rnd(100))
	}
end

function update_dot()
	if draw then
		draw=false
		local pos=gen_rnd_pos()
		dot.x=pos.x
		dot.y=pos.y
	end
end

function draw_dot()
	spr(
		dot.spr,
		dot.x,
		dot.y
	)

	--[[
	circ(
		dot.x+dot.hb.x,
		dot.y+dot.hb.y,
		dot.hb.r,
		8
	)
	rect(
		dot.x+dot.hb.x,
		dot.y+dot.hb.y,
		dot.x+dot.hb.x+3,
		dot.y+dot.hb.y+3,
		8
	)]]

end
