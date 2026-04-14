package snake
import rand "core:math/rand"
import rl "vendor:raylib"

WINDOW_SIZE :: 1000
GRID_WIDTH :: 20
CELL_SIZE :: 16
CANVAS_SIZE :: GRID_WIDTH * CELL_SIZE
Vec2i :: [2]int
TICK_RATE :: 0.13
MAX_SNAKE_LENGTH :: GRID_WIDTH * GRID_WIDTH

snake: [MAX_SNAKE_LENGTH]Vec2i
snakeLength: int
tickTimer: f32 = TICK_RATE
move_direction: Vec2i
blockAdress: Vec2i

addHead :: proc() {
	tails := snake[snakeLength - 1]
	snake[snakeLength] = tails - {0, 1}
	snakeLength += 1
}

moveBlock :: proc() {
	rand_x := rand.int_max(GRID_WIDTH)
	rand_y := rand.int_max(GRID_WIDTH)
	blockAdress = {rand_x, rand_y}
}


main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(WINDOW_SIZE, WINDOW_SIZE, "hello from raylib")

	startHeadPos := Vec2i{GRID_WIDTH / 2, GRID_WIDTH / 2}
	snake[0] = startHeadPos
	snakeLength = 1
	addHead()
	addHead()

	move_direction = {0, 1}
	// 	APPLICATION LOOP
	for !rl.WindowShouldClose() {
		// INPUT BLOCK
		if rl.IsKeyDown(.UP) && move_direction.y != 1 {
			move_direction = {0, -1}
		}
		if rl.IsKeyDown(.DOWN) && move_direction.y != -1 {
			move_direction = {0, 1}
		}
		if rl.IsKeyDown(.LEFT) && move_direction.x != 1 {
			move_direction = {-1, 0}
		}
		if rl.IsKeyDown(.RIGHT) && move_direction != -1 {
			move_direction = {1, 0}
		}

		tickTimer -= rl.GetFrameTime()
		if tickTimer <= 0 {
			// UPDATE BLOCK
			nextPos := snake[0]
			snake[0] += move_direction
			headX := snake[0].x
			headY := snake[0].y
			switch {
			case headX < 0:
				snake[0].x = GRID_WIDTH - 1
			case headX > GRID_WIDTH:
				snake[0].x = 0
			case headY < 0:
				snake[0].y = GRID_WIDTH - 1
			case headY > GRID_WIDTH:
				snake[0].y = 0
			}

			for i in 1 ..< snakeLength {
				curentPos := snake[i]
				snake[i] = nextPos
				nextPos = curentPos
			}
			if (snake[0] == blockAdress) {
				addHead()
				moveBlock()
			}
			tickTimer = TICK_RATE + tickTimer
		}

		// DRAW BLOCK 
		{
			rl.BeginDrawing()
			rl.ClearBackground({43, 23, 43, 255})
			camera := rl.Camera2D {
				zoom = f32(WINDOW_SIZE) / CANVAS_SIZE,
			}


			rl.BeginMode2D(camera)
			for i in 0 ..< snakeLength {
				partRect := rl.Rectangle(
					{
						f32(snake[i].x) * CELL_SIZE,
						f32(snake[i].y) * CELL_SIZE,
						CELL_SIZE,
						CELL_SIZE,
					},
				)
				rl.DrawRectangleRec(partRect, rl.WHITE)
			}
			blockRect := rl.Rectangle(
				{
					f32(blockAdress.x) * CELL_SIZE,
					f32(blockAdress.y) * CELL_SIZE,
					CELL_SIZE,
					CELL_SIZE,
				},
			)
			rl.DrawRectangleRec(blockRect, rl.BLACK)

			rl.EndMode2D()
			rl.EndDrawing()
		}
	}
	rl.CloseWindow()
}
