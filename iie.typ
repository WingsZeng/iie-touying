#import "@preview/touying:0.6.1": *

#let header(self) = {
  show: text.with(size: 36pt, fill: self.colors.primary, weight: "bold")
  place(top, {
    v(130%)
    block(
      // fill: blue.lighten(80%), // Debug fill
      inset: 5.8%,
      height: 100%,
      components.left-and-right(
        text(utils.call-or-display(self, self.store.header)),
        utils.call-or-display(self, self.store.header-right),
      )
    )
  })
}

#let slide(body) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(
    self,
    config-page(
      header: header,
    ),
  )
  let body = context {
    let current-sub-heading = utils.current-heading(level: 3)
    v(15%)
    if current-sub-heading != none  {
      set text(size: 20pt, weight: "bold")
      block(
        fill: rgb("#fbe4d4"),
        inset: (y: 0.3em, left: -0.3em),
        width: 50%,
        grid(
          columns: (auto, auto),
          align: horizon,
          [#text(sym.square.filled, size: 0.7em)],
          [#h(0.3em) #current-sub-heading.body],
        )
      )
      v(-0.5em)
    }
    body
  }
  touying-slide(
    self: self,
    body,
  )
})

#let title-slide(
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true),
    config-page(
      background: image("bg-title.pdf", width: 100%, height: 100%),
      margin: 0em,
      header: none, 
      footer: none,
    )
  )
  let info = self.info + args.named()
  let body = {
    // Title Block: A fixed block at the top-center
    place(top + center, dy: 15%, {
      block(
        width: 80%,
        height: 15%,
        // fill: blue.lighten(80%), // Debug fill
        align(center + horizon, {
          set text(fill: white)
          text(38pt, info.title)
        })
      )
    })

    // Info Block: A fixed block in the bottom-right quadrant
    place(bottom + right, dx: -5%, dy: 0%, {
      block(
        width: 45%,
        height: 30%,
        // fill: blue.lighten(80%), // Debug fill
        align(top + left, {
          set text(fill: self.colors.primary, size: 20pt)
          info.info
        })
      )
    })
  }

  touying-slide(self: self, body)
})

#let ending-slide(body) = touying-slide-wrapper(self => {
  let self = utils.merge-dicts(
    self,
    config-common(freeze-slide-counter: true), 
    config-page(
      background: image("bg-ending.pdf", width: 100%, height: 100%),
      margin: 0em,
      header: none, 
      footer: none
    )
  )
  let body = {
      block(
        width: 50%,
        height: 50%,
        // fill: blue.lighten(80%), // Debug fill
        align(center + horizon, {
          set text(size: 40pt, weight: "bold")
          body
        })
      )
  }
  touying-slide(self: self, body)
})

#let custom-progressive-outline(
  self: none,
  alpha: 60%,
  level: auto,
  numbered: (false,),
  filled: (false,),
  paged: (false,),
  text-fill: none,
  text-size: none,
  text-weight: none,
  vspace: none,
  title: none,
  indent: (0em,),
  fill: (repeat[.],),
  short-heading: true,
  cover-fn: body => body,
  uncover-fn: body => body,
  ..args,
) = components.progressive-outline(
  alpha: alpha,
  level: level,
  transform: (cover: false, alpha: alpha, ..args, it) => {
    let array-at(arr, idx) = arr.at(idx, default: arr.last())
    let set-text(level, body) = {
      set text(fill: (
        if cover {
          utils.update-alpha(array-at(text-fill, level - 1), alpha)
        } else {
          array-at(text-fill, level - 1)
        }
      )) if type(text-fill) == array and text-fill.len() > 0
      set text(
        size: array-at(text-size, level - 1),
      ) if type(text-size) == array and text-size.len() > 0
      set text(
        weight: array-at(text-weight, level - 1),
      ) if type(text-weight) == array and text-weight.len() > 0
      body
    }
    let body = {
      if type(vspace) == array and vspace.len() > it.level - 1 {
        v(vspace.at(it.level - 1))
      }
      h(range(1, it.level + 1).map(level => array-at(indent, level - 1)).sum())
      set-text(
        it.level,
        {
          if array-at(numbered, it.level - 1) {
            numbering(it.element.numbering, ..counter(heading).at(it.element.location()))
            h(.3em)
          }
          link(
            it.element.location(),
            {
              if short-heading {
                utils.short-heading(self: self, it.element)
              } else {
                it.element.body
              }
              box(
                width: 1fr,
                inset: (x: .2em),
                if array-at(filled, it.level - 1) {
                  array-at(fill, level - 1)
                },
              )
              if array-at(paged, it.level - 1) {
                numbering(
                  if page.numbering != none {
                    page.numbering
                  } else {
                    "1"
                  },
                  ..counter(page).at(it.element.location()),
                )
              }
            },
          )
        },
      )
    }
    if cover {
      cover-fn(body)
    } else {
      uncover-fn(body)
    }
  },
  title: title,
  ..args,
)


#let outline-slide(
  level: none,
  cover-marker: [•],
  uncover-marker: sym.triangle.small.r.filled,
  uncover-fill: none,
  toc: false,
  ..args,
) = touying-slide-wrapper(self => {
  self = utils.merge-dicts(
    self,
    config-page(
      header: header
    )
  )
  self.store.header = self.store.outline-title
  let uncover-fill = if uncover-fill != none {
    uncover-fill
  } else {
    self.store.uncover-fill
  }
  let body = {
    v(15%)
    let cover-fn(body) = {
      grid(
        columns: (.5em, auto),
        column-gutter: .3em,
        align: (right, left),
        box(width: .5em, align(right, cover-marker)),
        body,
      )
      v(.5em)
    }
    let uncover-fn(body) = {
      set text(fill: uncover-fill)
      grid(
        columns: (.5em, auto),
        column-gutter: .3em,
        align: (right, left),
        box(width: .5em, align(right, uncover-marker)),
        body,
      )
      v(.5em)
    }
    
    components.adaptive-columns(
      text(
        size: 24pt,
        weight: "bold",
        custom-progressive-outline(
          alpha: 100%,
          level: level,
          depth: 1,
          cover-fn: if (toc) {uncover-fn} else {cover-fn},
          uncover-fn: if (toc) {cover-fn} else {uncover-fn},
          ..args.named(),
        ),
      ),
    )
  }
  touying-slide(
    self: self,
    body,
  )
})

#let new-section-slide(
  level: 1,
  ..args,
  body,
) = outline-slide(
  level: level,
  ..args,
  body,
)

#let iie-theme(
  header: self => utils.display-current-heading(
    setting: utils.fit-to-width.with(grow: false, 100%),
    depth: self.slide-level,
  ),
  header-right: none,
  outline-title: utils.i18n-outline-title,
  primary: rgb("#0470b2"),
  alert-fill: red,
  ..args,
  body,
) = {
  show: touying-slides.with(
    config-page(
      paper: "presentation-16-9",
      background: image("bg-content.pdf", width: 100%, height: 100%),
      header: header,
      margin: (x: 7%),
      footer-descent: 0em,
    ),
    config-methods(
      init: (self: none, body) => {
        set text(size: 16pt)
        show heading.where(level: 3): it => {}
        body
      },
      alert: (self: none, it) => text(fill: alert-fill, it)
    ),
    config-common(
      slide-fn: slide,
      new-section-slide-fn: new-section-slide,
      slide-level: 3
    ),
    config-colors(
      neutral-light: gray,
      neutral-lightest: rgb("#ffffff"),
      neutral-darkest: rgb("#000000"),
      primary: primary,
    ),
    config-store(
      header: header,
      header-right: header-right,
      outline-title: outline-title,
      uncover-fill: alert-fill,
    ),
    ..args,
  )

  body
}
