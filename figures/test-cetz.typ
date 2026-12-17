#import "@preview/cetz:0.5.3"

#cetz.canvas({ 
  import cetz.draw: *
  let a = (0,0)
  let b = (-1,1)
  let c = (1,0)
  let angle = cetz.vector.angle2(a,b)
  content((0,0), [#angle])
  line(a,b)
  circle(a, radius: 0.1, fill: red, stroke: none)
  circle(b, radius: 0.1, fill: blue, stroke: none)
  rotate(z: angle)
  line(a, c)
  circle(a, radius: 0.1, fill: red, stroke: none)
  circle(c, radius: 0.1, fill: blue, stroke: none)

  content((0,-1), [#type(a)])
})

#cetz.canvas({ 
  import cetz.draw: *
    let a = (0,0)
    let b = (1,1)
    let c = (2,2)
    let angle-b-a = cetz.vector.angle2(b,a)
    let angle-b-c = cetz.vector.angle2(b,c)
    content(a, [#angle-b-a])
    content(c, [#angle-b-c])
    line(a,b,c, name: "track-1")
    
    line("track-1.start", (10,0))
  get-ctx(ctx =>{

    let (ctx, start_coord) = cetz.coordinate.resolve(ctx, ())
    let test-angle = cetz.vector.angle2(start_coord,c)
    content(b, [#start_coord])
  /*   circle(a, radius: 0.1, fill: red, stroke: none)
    circle(b, radius: 0.1, fill: blue, stroke: none)
    rotate(z: angle)
    line(a, c)
    circle(a, radius: 0.1, fill: red, stroke: none)
    circle(c, radius: 0.1, fill: blue, stroke: none)

    content((0,-1), [#type(a)]) */
  })
})