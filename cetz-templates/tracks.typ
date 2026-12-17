
#import "@preview/cetz:0.5.3"
// TODO how to set the style of the label global?


/* The idea is to have seperat function for gauge, curve-outline and straight-outline. These function contain the basic shapes. Thus they are closed and can be used for booleans. In the track function the shapes will be combined, the anchors are added and the function provide set style, which will get passed to the contour functions */

#let get-curve-parameters(length, track-spacing)={
  // This doesn't work yet
  // TODO how to return an array of values?
  // ! make this work and remove the calculation out of track and switch
      let y = calc.sqrt(calc.pow(length,2)+calc.pow(track-spacing/2,2))

    let alph = calc.asin((track-spacing/2)/y)
    let bet = 180deg - 90deg - alph
    let gam = 90deg - alph
    let curve-angle = 180deg - 2* gam
    
    let middle-r = (y/2) / calc.sin(curve-angle/2)
    let outer-r = middle-r + height/2
}

#let connector(a, track-height, name: none, connector-stroke:  0.5pt + black) = {
  // TODO change crown and trunk parameters according the straight track
  // TODO add fill option
  // TODO if I put the boolean into a group, I cant use the boolean in straigth and curve. 
  // TODO If I only put the elements into a group and use boolean outsite the group I can't access the elements inside the group
  import cetz.draw:*
  let crown-r = 1/7 * track-height
  let trunk-l = 3/14 * track-height // TODO this definition is a problem if I change only the length. Then it doesn't get propotional larger, because the height don't change. Adapt so that it changes propotionally - length should depend on height 
  rect((rel: (0, -crown-r/2), to: (a)), (rel: (trunk-l+crown-r, crown-r)), name: "trunk", stroke: none)
  circle("trunk.east", radius: crown-r, name: "crown", stroke: none)

  boolean(
    "trunk",
    "crown",
    op:"union",
    name: name,
    stroke: connector-stroke
  )
}

#let gauge(a, length, stroke-style, belt-h, name: none) = {
  // TODO make it possible to access only top or bottom gauge
  import cetz.draw:*
  group(
    name: name, 
    {
      set-origin(a)
      line((0, 4*belt-h), (rel: (length,0)), name: "top-gauge", stroke: stroke-style)
      line((0, -4*belt-h),(rel: (length,0)), stroke: stroke-style)
    }
  )
}

#let gauge-curved(a, length, middle-r, curve-angle, stroke-style, belt-h, name: none) = {
  // TODO make it possible to access only top or bottom gauge
  import cetz.draw:*
  group(
    name: name, 
    {
      set-origin(a)
      arc((0, 4*belt-h), start: 270deg, delta: curve-angle, radius: middle-r - 4*belt-h, stroke: stroke-style)
      arc((0, - 4*belt-h), start: 270deg, delta: curve-angle, radius: middle-r + 4*belt-h, stroke: stroke-style)
    }
  )
}

#let straight-contour(length, height, stroke-style, fill-style, name: none) = {
  import cetz.draw:*
  rect((0,-height/2), (rel: (length,height)), name:"body", stroke: none)
  connector("body.west", height, name: "west-connector", connector-stroke: none)
  connector("body.east", height, name: "east-connector", connector-stroke: none)

  boolean(
    "body",
    "east-connector",
    op: "union",
    name: "body-east-con",
    stroke: none
  )
  boolean(
    "body-east-con",
    "west-connector",
    op: "difference",
    name: name,
    stroke: stroke-style,
    fill: fill-style
  )
}

#let curve-contour(height, curve-angle, outer-r, stroke-style, fill-style, name: none) = {
  import cetz.draw:*
  group(
    name: "body-curved",
    {
      
      merge-path(
        close: true,
        stroke: none,
        {
        // TODO measure the angles of the prevoius element to set the angle of the next element. Or is this not neede, because the angles will not change, even though the size will maybe change?
        
        line((0, height/2), (rel: (0, - height)), name:"vertical-line")
        arc((), start: 270deg, delta: curve-angle, radius: outer-r, name: "outer-curve")
        line((), (rel: (angle: curve-angle + 90deg, radius: height)), name: "diagonal-line")
        arc((), start: curve-angle + 270deg, delta: -curve-angle, radius: outer-r - height, name: "inner-curve")
      })
    }
  )
  connector("body-curved.vertical-line.mid", height, name: "west-connector", connector-stroke: none)
  rotate(z: curve-angle) // TODO is there a better way to turn the connector, than change the rotation twice? If I put the connector into a group the boolean doesn't work anymore
  connector("body-curved.diagonal-line.mid", height, connector-stroke: none, name: "east-connector")
  rotate(z: - curve-angle)

    boolean(
      "body-curved",
      "east-connector",
      op: "union",
      name: "body-east-con",
      stroke: none
    )
    boolean(
      "body-east-con",
      "west-connector",
      op: "difference",
      name: name,
      stroke: stroke-style,
      fill: fill-style
    )
}

#let track(
  a, // TODO rename (origin)
  name: none,
  curved: "straight", // TODO raise an error if straight, left or right is written wrong
  rotation: 0deg, // TODO implement in straight, curve and dashed track. It is either another point or an angle
  dashed-straight: false, // TODO name only dashed and raise an error if curve is also true. We don't need a dashed curve
  label: none,
  dashed-track-stroke: auto,
  dashed-gauge-stroke: auto,
  dashed-length: auto,  
  track-stroke: auto, 
  track-fill: auto,
  gauge-stroke: auto,
  length: auto,
  height: auto,
  track-spacing: auto,
  belt-amount:auto,
  debug-resolve: false // TODO delete
  /* 
  Idea for the rotation: orientate at the concept of context: you have to enter a second coordinate odr an angle. I would need additionally a direction for the curve (left/right in draw direction )
  
   */

) = {
  // TODO Do I need to make the gauge and connectr accessible from the outside?
  import cetz.draw:*
  get-ctx(ctx => {   
    let style-default = (
      length: 2,
      height: 1,
      track-spacing: 1.6569,
      belt-amount: 14, // TODO Should I make this private, sos that no one can change this value?
      track-stroke: 0.7pt + black,
      gauge-stroke: 2.1pt + gray, // TODO the thickness should depend on the belt height
      track-fill: none,
      dashed-track-stroke: (paint: black, thickness: 0.7pt, dash: "dashed"),
      dashed-gauge-stroke: (paint: gray, thickness: 2.1pt, dash: "dashed"),
      dashed-length: 2, // TODO access the value of length, so that dashed-length changes globally, when the length get changed globally
    )

    let style-segment = (
      length: length,
      height: height,
      track-spacing: track-spacing,
      belt-amount: belt-amount,
      track-stroke: track-stroke,
      gauge-stroke: gauge-stroke,
      track-fill: track-fill,
      dashed-track-stroke: dashed-track-stroke,
      dashed-gauge-stroke: dashed-gauge-stroke,
      dashed-length: dashed-length
    )

    let track-style = cetz.styles.resolve(ctx.style, root: "track", base: style-default, merge: style-segment)

    let ratio-track-spacing-length = 0.8284 // track-spacing = 0.8284*length
    let belt-h = track-style.height/track-style.belt-amount

    // automated calculation of the angle
    let rot-angle = 0deg
    let (ctx, a-vec) = cetz.coordinate.resolve(ctx, a)
    
    if type(rotation) == array{ 
      // TODO find a way to check if angle is a vector, not only an array
      // TODO check if this works, the preferred workflow, don't need this option
      rot-angle = cetz.vector.angle2(vec, a-vec) - 90deg  // the order of (vec, a-vec) matters, so it mankes a difference if angle is south-east or north-east
    }
    else if type(rotation) == str{
      let (ctx, vec) = cetz.coordinate.resolve(ctx, rotation)
      rot-angle = cetz.vector.angle2(vec, a-vec) - 90deg //-90deg because the standard orientation is not 0deg, but 90deg.
    }
    if type(rotation) == angle{
      rot-angle = rotation
    }
    else{
      // TODO this assert doesn't show any message in the terminal
      assert(
        true,
        message: "The type of track(rotation:) has to be either an angle, a vector or a string which passes an anchor"
      )
    }
    
    let dashed-track() = {
      // TODO add fill option
      group(
        name: name,
        {
          set-origin(a)  
          rotate(z: rot-angle)
          line((0,track-style.height/2), (rel: (track-style.dashed-length, 0)), name: "top-line", stroke: track-style.dashed-track-stroke)
          line((0, -track-style.height/2), (rel: (track-style.dashed-length, 0)), stroke: track-style.dashed-track-stroke, name: "bottom-line")
          gauge((0,0), track-style.dashed-length, track-style.dashed-gauge-stroke, belt-h)
          content((track-style.dashed-length/2,0), [#label])

          anchor("center", (track-style.dashed-length/2,0))
          anchor("north", "top-line.mid")
          anchor("north-east", "top-line.end")
          anchor("east", (track-style.dashed-length,0))
          anchor("south-east", "bottom-line.end")
          anchor("south", "bottom-line.mid")
          anchor("south-west", "bottom-line.start")
          anchor("west", (0,0))
          anchor("north-west", "top-line.start")

          anchor("default", "east")
          anchor("end", "default")
          anchor("start", "west")
          anchor("forward", "bottom-line.end")
          anchor("backward", "top-line.start")
          
          anchor("track-spacing-south", (0,-track-style.track-spacing))
          anchor("track-spacing-north", (0,track-style.track-spacing))
        }
      )
    }
    let straight() = {
      // To have no gauge set stroke to 0pt
      // TODO add rotation, so that it automatically fits on a previous curve 
      // TODO how to make set-gauge style possible, to set the style once and apply it to all elements 

      group(
        name: name,
        {
          set-origin(a)
          rotate(z: rot-angle)
          straight-contour(track-style.length,track-style.height,track-style.track-stroke,track-style.track-fill)
          gauge((0,0), track-style.length, track-style.gauge-stroke, belt-h)
          straight-contour(track-style.length,track-style.height,track-style.track-stroke, none)
          content((track-style.length/2,0), [#label]) // TODO change style of content globally with set-style 

          anchor("default", (track-style.length,0))

          anchor("center", (track-style.length/2,0))
          anchor("north", (track-style.length/2, track-style.height/2))
          anchor("north-east", (track-style.length, track-style.height/2))
          anchor("east", (track-style.length, 0))
          anchor("south-east", (track-style.length, -track-style.height/2))
          anchor("south", (track-style.length/2, -track-style.height/2))
          anchor("south-west", (0, -track-style.height/2))
          anchor("west", (0,0))
          anchor("north-west", (0, track-style.height/2))

          anchor("end", "default")
          anchor("start", (0,0))
          anchor("forward", "south-east")
          anchor("backward", "north-west")

          anchor("track-spacing-south", (0,-track-style.track-spacing))
          anchor("track-spacing-north", (0,track-style.track-spacing))

        }
      )  
    }

    let curve() = {
      // TODO make it possible to change track-style.length and track spacing. But the ratio has to stay the same. So the curve angle stays at 45deg
      // TODO set style either set track-spacing or the curve angle. Implement two ways of calculation. One to calculate the track spacing if angle is given and one to calculate the angle if the track spacing is given
      // TODO BUG: If you draw a full circle, there are some connectors where the connector is not included in the body, so the line goes through the connection of body and connector
      let y = calc.sqrt(calc.pow(track-style.length,2)+calc.pow(track-style.track-spacing/2,2))

      let alph = calc.asin((track-style.track-spacing/2)/y)
      let bet = 180deg - 90deg - alph
      let gam = 90deg - alph
      let curve-angle = 180deg - 2* gam
      
      let middle-r = (y/2) / calc.sin(curve-angle/2)
      let outer-r = middle-r + track-style.height/2
      

      group(
        name: name,
      {
        /* 
        - the curve has to have the same length in x direction
        - a left/ right combination has to have the same length as the two straigth tracks 
        - a left right combination should end in a new track, with a good distance to the previous track*/
        set-origin(a)

        if curved == "left" {
          rotate(z: rot-angle)
        }
        if curved == "right" {
          rotate(z: rot-angle, x: 180deg)
        }

        
        curve-contour(track-style.height, curve-angle, outer-r, track-style.track-stroke, track-style.track-fill)
        gauge-curved((0,0), track-style.length, middle-r, curve-angle, track-style.gauge-stroke, belt-h)
        curve-contour(track-style.height, curve-angle, outer-r, track-style.track-stroke, none)
        content((track-style.length/2,0), [#label]) // TODO change style of content globally with set-style 

        arc((0,0), start: 270deg, delta: curve-angle, radius: middle-r, name: "help-arc", stroke: none)

        /* Why there are different anchors dpending on right or left:
        
        the right curve is the left curve mirrored along the x axis. If you don't change the anchors north and south, and thus forward and backward are also mirrored. That leads to confusion. Thats why different anchors are mandatory */
        
        if curved == "left" {
          // ? body-curved is defined in the function curve-contour Why does it recognize the name at this point of the code?
          anchor("center", "help-arc.mid")
          anchor("north", "body-curved.inner-curve.mid") // TODO rename to inner-mid?
          anchor("north-east", "body-curved.inner-curve.start") // TODO rename to inner-end
          anchor("east", "body-curved.diagonal-line.mid") // TODO rename to end
          anchor("south-east", "body-curved.outer-curve.end") // TODO rename to outer-end? - and so on
          anchor("south", "body-curved.outer-curve.mid")
          anchor("south-west", "body-curved.outer-curve.start")
          anchor("west", "body-curved.vertical-line.mid")
          anchor("north-west", "body-curved.vertical-line.start")

          anchor("end", "east")
          anchor("start", "west")
          anchor("forward", "south-east")
          anchor("backward", "north-west")
  
          anchor("track-spacing-south", (0,-track-style.track-spacing))
          anchor("track-spacing-north", (0,track-style.track-spacing))

          anchor("default", "end")
        }
        if curved == "right"{
          anchor("center", "help-arc.mid")
          anchor("north", "body-curved.outer-curve.mid") // TODO rename to inner-mid?
          anchor("north-east", "body-curved.outer-curve.end") // TODO rename to inner-end
          anchor("east", "body-curved.diagonal-line.mid") // TODO rename to end
          anchor("south-east", "body-curved.inner-curve.start") // TODO rename to outer-end? - and so on
          anchor("south", "body-curved.inner-curve.mid")
          anchor("south-west", "body-curved.inner-curve.end")
          anchor("west", "body-curved.vertical-line.mid")
          anchor("north-west", "body-curved.vertical-line.end")

          anchor("end", "east")
          anchor("start", "west")
          anchor("forward", "south-east")
          anchor("backward", "north-west")
  
          anchor("track-spacing-south", (0,track-style.track-spacing))
          anchor("track-spacing-north", (0,-track-style.track-spacing))

          anchor("default", "end")
        }
      }
    )
  }

    if debug-resolve == true {
      content((0,0), [#track-style])
    }
    else if curved == "straight" and dashed-straight == false {
      straight()
    }
    else if curved == "left" or curved == "right" {
      // Even if dashed-straight is true the curve gets drawn
      // The shape is more important than the style
      // Currently there is no extra shape for dashed curves 
      curve()
    }
    else if dashed-straight == true and curved == "straight" {
      // TODO add a warning that curved has to be false to see a dashed straigth
      dashed-track()
    }


  })
}

#let switch() = {
  import cetz.draw:*
  get-ctx(ctx => {
    // TODO sync this with the parameters of track
    let length = 3.5
    let height = 1
    let track-spacing = 0.8284*length
    let belt-amount = 14
    let belt-h = height/belt-amount
    // the angle calculation has to be in sync between track and switch
    // put it into the curve contour?
    let y = calc.sqrt(calc.pow(length,2)+calc.pow(track-spacing/2,2))

    let alph = calc.asin((track-spacing/2)/y)
    let bet = 180deg - 90deg - alph
    let gam = 90deg - alph
    let curve-angle = 180deg - 2* gam
    
    let middle-r = (y/2) / calc.sin(curve-angle/2)
    let outer-r = middle-r + height/2

    gauge((0,0),length, 2.1pt + gray, belt-h)
    gauge-curved((0,0), length, middle-r, curve-angle, 2.1pt + gray, belt-h)

    straight-contour(length, height, none, none, name: "straight-1")
    curve-contour(height,curve-angle,outer-r, none, none, name: "curve-1")
    // track((0,0), gauge-stroke: none, name: "track-1")
    // track("track-1.start", gauge-stroke: none, curved: "left", name: "curve-1")
    //circle((0,0), name: "circle")

    boolean(
      "curve-1",
      "straight-1",
      op: "union",
      stroke: black
    )


  })
}



#let calc-radius(labeling: true) = {
  import cetz.draw: *
  // TODO find the relation between L and h(track-spacing) so curve angle is 45 deg
  let body-l = 2
  let body-h = 1
  let belt-amount = 14
  let belt-h = body-h/belt-amount
  let track-spacing = 2

  let y = calc.sqrt(calc.pow(body-l,2)+calc.pow(track-spacing/2,2))

  let alph = calc.asin((track-spacing/2)/y)
  let bet = 180deg - 90deg - alph
  let gam = 90deg - alph
  let curve-angle = 180deg - 2* gam
  
  let middle-r = (y/2) / calc.sin(curve-angle/2)
  let outer-r = middle-r + body-h/2

  set-style(line: (stroke: gray))

  circle((0,0), radius: 0.1, stroke: none, fill: blue, name: "origin")
  circle((rel: (body-l, track-spacing/2)), radius: 0.1, stroke: none, fill: blue, name: "mid-point")
  circle((rel: (0, middle-r), to: "origin"), radius: 0.1, stroke: none, fill: blue, name: "circle-center")

  line("origin", (body-l, 0), name: "L")
  line("L.end", "mid-point", name: "h")
  line("origin", "mid-point", name: "y")
  line("origin", (rel: (0,middle-r)), name: "radius-vertical")
  line("mid-point", (rel: (angle: 270deg-(bet+gam), radius: middle-r)), name: "radius-diagonal")

  arc("origin", start: 270deg, delta: curve-angle, radius: middle-r, name: "radius", stroke: red)

  if labeling == true {
      content("L.mid", [L])
    content("h.mid", [h])
    content("y.mid", [y])
    content("radius-diagonal.mid", [r])
    content("radius-vertical.mid", [r])
    cetz.angle.angle("L.start",  "L.end", "y.end", radius: 30%, label: $alpha$)
    cetz.angle.angle("y.end",  "y.start", "h.start", radius: 30%, label: $beta$)
    cetz.angle.angle("L.start",   "y.end", "radius-vertical.end", radius: 30%, label: $gamma$)
    cetz.angle.angle("y.end", "radius-diagonal.end", "y.start",  radius: 30%, label: $gamma$)
    cetz.angle.angle("circle-center", "radius-vertical.start", "radius-diagonal.start",   radius: 30%, label: $theta$)

    //line("origin", ())

    content((0, -1), [
      $alpha$ = #alph\
      $beta$ = #bet\
      $gamma$ = #gam\
      $theta$ = curve-angle = #curve-angle
    ])

  }


}

#set page(height: auto)

#cetz.canvas({
  import cetz.draw: *
  track((), debug-resolve: true)

})


#cetz.canvas({
  import cetz.draw: *
  calc-radius()

})

#cetz.canvas({
  import cetz.draw: *
  calc-radius(labeling: false)
  track((0,0), curved:true)
})


/* BRAINSTORM mit MArtin
track-segment nennen, damit man noch nen layer drüber legen kann

curved: true - ersetzen durch curv: left/right

statt elementeweise definieren: Anfang und ende festlegen und menge an Elementen angeben - darüber länge eines elements festlegen


 */


/* #import "@preview/cetz:0.4.2"
#import cetz.draw: *

/// Draws one straight track row (solid segments plus optional dashed edge segments) inside `#cetz.canvas({ … })`.
#let straight-segment(
  segment-x,
  y,
  row-index,
  connector,
  side-wall-height,
  label: auto,
  outline-stroke: (paint: black, thickness: 0.4pt),
  rail-stroke: (paint: gray, thickness: 1.2pt),
  label-size: 6pt,
) = {
  let segment-label(value, segment-label) = {
    if segment-label == auto { value } else { segment-label }
  }

  let segment-center = (
    segment-x + connector.segment-width / 2,
    y + connector.segment-height / 2,
  )

  let top-rail-y = y + connector.rail-offset
  let bottom-rail-y = y + connector.segment-height - connector.rail-offset

  let draw-rails(stroke) = {
    line(
      (segment-x, top-rail-y),
      (segment-x + connector.segment-width, top-rail-y),
      stroke: stroke,
    )
    line(
      (segment-x, bottom-rail-y),
      (segment-x + connector.segment-width, bottom-rail-y),
      stroke: stroke,
    )
  }

  let draw-track-segment-outline() = {
    merge-path(
      {
        line(
          (segment-x, y),
          (rel: (connector.segment-width, 0)),
          (rel: (0, side-wall-height)),
          (rel: (connector.corner-radius, 0)),
        )
        arc((rel: (0, 0)), radius: connector.corner-radius, start: -145deg, stop: 145deg)
        line(
          (rel: (0, 0)),
          (rel: (-connector.corner-radius, 0)),
          (rel: (0, side-wall-height)),
          (rel: (-connector.segment-width, 0)),
          (rel: (0, -side-wall-height)),
          (rel: (connector.corner-radius, 0)),
        )
        arc((rel: (0, 0)), radius: connector.corner-radius, start: 145deg, stop: -145deg)
        line((rel: (0, 0)), (rel: (-connector.corner-radius, 0)))
      },
      close: true,
      stroke: outline-stroke,
    )
  }

  group(
    name: "track-segment-" + str(segment-x) + "-" + str(row-index),
    {
      draw-track-segment-outline()
      draw-rails(rail-stroke)
    },
  )
  content(
    segment-center,
    text(fill: gray, size: label-size)[#segment-label(segment-x, label)],
    anchor: "center",
  )
}

/// BRIO type-E curved: 1/8 circle (45°). Centerline radius is 202 mm relative to
/// type-A length 144 mm (= `connector.segment-width`). `direction` is `"left"`
/// (toward +y) or `"right"` (toward -y) for travel in +x at the entry end.
#let curve-segment(
  segment-x,
  y,
  row-index,
  connector,
  side-wall-height,
  direction,
  label: auto,
  outline-stroke: (paint: black, thickness: 0.4pt),
  rail-stroke: (paint: gray, thickness: 1.2pt),
  label-size: 6pt,
) = {
  assert(
    direction == "left" or direction == "right",
    message: "curve-segment direction must be \"left\" or \"right\", got: " + repr(direction),
  )

  let segment-label(value, segment-label) = {
    if segment-label == auto { value } else { segment-label }
  }

  let half-h = connector.segment-height / 2
  // BRIO E: centerline radius 202 mm; A length 144 mm
  let r-center = connector.segment-width * 202 / 144
  let r-outer = r-center + half-h
  let r-inner = r-center - half-h
  let r-rail-outer = r-outer - connector.rail-offset
  let r-rail-inner = r-inner + connector.rail-offset

  let entry-center = (segment-x, y + half-h)
  let turn-left = direction == "left"

  // Circle centre sits to the inside of the turn; entry heading is +x.
  let (cx, cy) = if turn-left {
    (entry-center.at(0), entry-center.at(1) + r-center)
  } else {
    (entry-center.at(0), entry-center.at(1) - r-center)
  }

  let start-angle = if turn-left { -90deg } else { 90deg }
  let stop-angle = if turn-left { -45deg } else { 45deg }

  let polar(radius, angle) = (
    cx + radius * calc.cos(angle),
    cy + radius * calc.sin(angle),
  )

  let mid-angle = (start-angle + stop-angle) / 2
  let label-pos = polar(r-center, mid-angle)

  // Outward unit vector along the track at an end (away from the piece).
  let end-outward(angle, at-exit) = {
    // Tangent for CCW travel: (-sin, cos); for CW: (sin, -cos).
    let (tx, ty) = if turn-left {
      (-calc.sin(angle), calc.cos(angle))
    } else {
      (calc.sin(angle), -calc.cos(angle))
    }
    if at-exit { (tx, ty) } else { (-tx, -ty) }
  }

  // Unit vector along the end face from outer rim toward inner rim.
  let face-outer-to-inner(angle) = (
    -calc.cos(angle),
    -calc.sin(angle),
  )

  let v-add(a, b) = (a.at(0) + b.at(0), a.at(1) + b.at(1))
  let v-scale(a, s) = (a.at(0) * s, a.at(1) * s)

  let entry-outer = polar(r-outer, start-angle)
  let entry-inner = polar(r-inner, start-angle)
  let exit-outer = polar(r-outer, stop-angle)
  let exit-inner = polar(r-inner, stop-angle)

  // Male exit — always traversed so along × outward < 0 (same winding as
  // straight-segment's right peg). Caller must start at `from` and end at `to`.
  // Typst calc.atan2 takes (x, y), unlike C's atan2(y, x).
  let draw-male-connector(from, to, along-travel) = {
    let outward = end-outward(stop-angle, true)
    let ref = calc.atan2(outward.at(0), outward.at(1))
    let r = connector.corner-radius
    line(
      from,
      (rel: v-scale(along-travel, side-wall-height)),
      (rel: v-scale(outward, r)),
    )
    arc(
      (rel: (0, 0)),
      radius: r,
      start: ref - 145deg,
      delta: 290deg,
    )
    line(
      (rel: (0, 0)),
      (rel: v-scale(outward, -r)),
      to,
    )
  }

  // Female entry — straight-segment left-end construction (entry face is vertical).
  let draw-female(from-inner-to-outer) = {
    let inward = (1, 0) // into the wood for heading +x
    let along = if from-inner-to-outer {
      if turn-left { (0, -1) } else { (0, 1) }
    } else {
      if turn-left { (0, 1) } else { (0, -1) }
    }
    let ref = 0deg
    let cross = along.at(0) * inward.at(1) - along.at(1) * inward.at(0)
    let start-pt = if from-inner-to-outer { entry-inner } else { entry-outer }
    let end-pt = if from-inner-to-outer { entry-outer } else { entry-inner }
    line(
      start-pt,
      (rel: v-scale(along, side-wall-height)),
      (rel: v-scale(inward, connector.corner-radius)),
    )
    if cross >= 0 {
      arc(
        (rel: (0, 0)),
        radius: connector.corner-radius,
        start: ref + 145deg,
        delta: -290deg,
      )
    } else {
      arc(
        (rel: (0, 0)),
        radius: connector.corner-radius,
        start: ref - 145deg,
        delta: 290deg,
      )
    }
    line(
      (rel: (0, 0)),
      (rel: v-scale(inward, -connector.corner-radius)),
      end-pt,
    )
  }

  let draw-track-segment-outline() = {
    // Left: outer→male(outer→inner)→inner reverse — male winding matches straight.
    // Right: reverse the loop so male still runs with the same winding.
    merge-path(
      {
        if turn-left {
          draw-female(true) // inner → outer
          arc(entry-outer, start: start-angle, stop: stop-angle, radius: r-outer)
          draw-male-connector(exit-outer, exit-inner, face-outer-to-inner(stop-angle))
          arc(exit-inner, start: stop-angle, stop: start-angle, radius: r-inner)
        } else {
          draw-female(false) // outer → inner
          arc(entry-inner, start: start-angle, stop: stop-angle, radius: r-inner)
          // along from inner → outer so along × outward < 0
          draw-male-connector(
            exit-inner,
            exit-outer,
            (
              -face-outer-to-inner(stop-angle).at(0),
              -face-outer-to-inner(stop-angle).at(1),
            ),
          )
          arc(exit-outer, start: stop-angle, stop: start-angle, radius: r-outer)
        }
      },
      close: true,
      stroke: outline-stroke,
    )
  }

  let draw-rails(stroke) = {
    arc(
      polar(r-rail-outer, start-angle),
      start: start-angle,
      stop: stop-angle,
      radius: r-rail-outer,
      stroke: stroke,
    )
    arc(
      polar(r-rail-inner, start-angle),
      start: start-angle,
      stop: stop-angle,
      radius: r-rail-inner,
      stroke: stroke,
    )
  }

  group(
    name: "curve-segment-" + direction + "-" + str(row-index),
    {
      draw-track-segment-outline()
      draw-rails(rail-stroke)
    },
  )
  content(
    label-pos,
    text(fill: gray, size: label-size)[#segment-label(direction, label)],
    anchor: "center",
  )
}

#let straight-track(
  track-y,
  row-index,
  track-begin: -2,
  track-end: 10,
  side-wall-height: none,
  scale: 1,
  edge-at-begin: false,
  edge-at-end: false,
  label-size: auto,
  outline-stroke: (paint: black, thickness: 0.4pt),
  rail-stroke: (paint: gray, thickness: 1.2pt),
  dashed-rail-stroke: (dash: "dashed", paint: gray, thickness: 1.2pt),
  end-boundary-stroke: (dash: "dashed", paint: black, thickness: 0.4pt),
) = {
  let _scale-stroke(stroke) = (
    ..stroke,
    thickness: stroke.thickness * scale,
  )

  let _segment-width = 1 * scale
  let _segment-height = 0.5 * scale
  let _connector = (
    segment-width: _segment-width,
    segment-height: _segment-height,
    rail-offset: 0.1 * scale,
    corner-radius: 0.05 * scale,
  )
  let _label-size = if label-size == auto { 6pt * scale } else { label-size }

  let _side-wall-height = if side-wall-height == none {
    _segment-height / 17 * 7.5
  } else {
    side-wall-height * scale
  }

  let _segment-label(segment-x, label) = {
    if label == auto { segment-x } else { label }
  }

  let _segment-center(segment-x, y) = (
    segment-x + _connector.segment-width / 2,
    y + _connector.segment-height / 2,
  )

  let _top-rail-y(y) = y + _connector.rail-offset
  let _bottom-rail-y(y) = y + _connector.segment-height - _connector.rail-offset

  let _draw-rails(segment-x, y, stroke) = {
    line(
      (segment-x, _top-rail-y(y)),
      (segment-x + _connector.segment-width, _top-rail-y(y)),
      stroke: stroke,
    )
    line(
      (segment-x, _bottom-rail-y(y)),
      (segment-x + _connector.segment-width, _bottom-rail-y(y)),
      stroke: stroke,
    )
  }

  let _draw-end-cell(segment-x, y, label: auto) = {
    line(
      (segment-x, y),
      (rel: (_connector.segment-width, 0)),
      stroke: _scale-stroke(end-boundary-stroke),
    )
    line(
      (segment-x, y + _connector.segment-height),
      (rel: (_connector.segment-width, 0)),
      stroke: _scale-stroke(end-boundary-stroke),
    )
    _draw-rails(segment-x, y, _scale-stroke(dashed-rail-stroke))
    content(
      _segment-center(segment-x, y),
      text(size: _label-size, fill: gray)[#_segment-label(segment-x, label)],
      anchor: "center",
    )
  }

  for segment-x in range(track-begin, track-end + 1) {
    let is-begin-edge = edge-at-begin and segment-x == track-begin
    let is-end-edge = edge-at-end and segment-x == track-end
    if is-begin-edge or is-end-edge {
      _draw-end-cell(segment-x, track-y, label: segment-x)
    } else {
      straight-segment(
        segment-x,
        track-y,
        row-index,
        _connector,
        _side-wall-height,
        outline-stroke: _scale-stroke(outline-stroke),
        rail-stroke: _scale-stroke(rail-stroke),
        label-size: _label-size,
      )
    }
  }
}
 */