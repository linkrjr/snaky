-- score

function init_score()
	score=0
	pos={
		x=0,
		y=120,
		clr=7
	}
end

function update_score()
	score+=1
end

function draw_score()
	print("score: "..score,pos.x,pos.y,pos.clr)
end