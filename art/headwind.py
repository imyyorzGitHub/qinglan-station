"""A short bob, cut to tuck under the chin and lift over the collar."""
from atelier import *

def taper(o,m,s):
    ink=pigment(o.hair_dark,o.hair,.26)
    warm=pigment(o.hair,o.hair_lit,.183)
    draft=1. if s>0 else -.976
    def curl(points,widths,tone,along=Y,ratio=.51,gloss=.0):
        # One side is tucked behind her ear. On the other, turn the
        # tips away from the cheek and let one strand escape the wind.
        def bend(x,y,z):
            top=step(130.24,134.16,z)
            gap=max(.0,x-16.137)
            inward=gap*mix(.112 if s>0 else .431,.513 if s>0 else .837,top)
            drape=step(1.6,7.7,gap)
            across=step(12.1,18.81,y)
            return V((s*(x-inward),y+inward*.841,
                      z-drape*(.657 if s>0 else 1.381)-.877*top*gap*.36-.27*across*s))
        points=[bend(*params) for params in points]
        def color(p,t,k):
            brush=cos(t*2.0+.75*sin(3.1*k))
            shade=.49*step(.38,.94,k)+.117*brush
            light=(.12+.63*gloss)*exp(-((k-.29-.123*sin(t*2.))/.27)**2)
            return pigment(pigment(tone,o.hair_dark,shade),o.hair_lit,light)
        first=len(m.v)
        m.tube(points,widths,tone,n=8 if max(widths)>1.2 else 6,res=3,axis=along,
               ratio=ratio,paint=color)
        for idx in range(first,len(m.v)):
            o.brush[idx]=m.uv[idx]
    m.set('Bob')
    # The locks behind the ear follow the nape. Leave a small window
    # around the ear and let a lower piece turn out into a loose point.
    curl([(13.59,4.61,139.953),(15.572,3.764,135.64),(17.108,4.234,131.92),
          (18.207,3.38,129.032),(19.821,2.043,127.47+draft),
          (21.779,1.644,127.812+1.116*draft),(22.462,1.914,128.62+1.24*draft)],
         [1.037,2.336,2.222,1.743,1.127,.497,.013],o.hair,Y,.535,.223)
    curl([(14.78,5.33,139.91),(16.643,4.65,134.637),(17.906,5.803,131.166),
          (18.657,6.26,127.394),(20.61,5.528,125.312+draft),
          (22.116,4.768,125.413+1.306*draft),(23.84,3.814,126.37+1.5*draft)],
         [.21,.331,.772,1.433,1.191,.41,.016],ink,Y,.611,.091)
    curl([(16.17,3.14,136.663),(17.71,2.621,132.117),(19.62,2.85,129.818),
          (21.135,3.141,129.612+.671*draft),(20.369,4.733,131.647+draft)],
         [.12,.41,.356,.173,.018],warm,Y,.533)
    curl([(14.66,.684,130.8),(14.754,-.311,127.104),(15.62,-1.699,124.739),
          (15.348,-2.181,121.277),(13.81,-2.146,120.001-.614*draft),
          (12.027,-2.342,119.691-.77*draft)],
         [.241,.621,1.324,1.248,.617,.023],ink,X,.847,.04)
    # A counter-wave over the back of the head. The higher strand
    # shines in the sun, then splits off to one side of the shorter curl.
    curl([(13.788,10.142,141.869),(15.441,10.209,137.12),(16.86,10.66,132.77),
          (18.109,12.627,130.16),(19.711,13.991,128.96-.77*draft),
          (21.429,15.641,129.612-.881*draft)],
         [.591,2.62,2.315,1.854,1.094,.021],o.hair,V((-.53*s,.847,.0)),.536,.279)
    curl([(12.736,13.692,138.752),(14.601,15.86,134.39),(14.397,17.909,129.657),
          (14.388,19.57,125.609),(13.017,21.997,122.37+draft),
          (10.392,23.661,121.821+draft),(8.681,24.108,122.443+1.251*draft)],
         [.123,1.782,2.164,2.371,1.273,.489,.019],o.hair,V((.82*s,-.57,.0)),.573,.159)
    curl([(11.55,12.148,140.867),(11.617,15.61,134.743),(13.083,17.61,132.174),
          (13.997,19.673,130.473),(13.876,21.68,129.91-.684*draft),
          (13.176,23.64,130.837-draft)],
         [.26,1.01,1.641,1.519,.739,.012],ink,V((.71*s,-.68,.0)),.501,.183)
    curl([(9.64,15.7,137.811),(10.466,17.917,132.94),(11.548,19.104,130.837),
          (11.68,22.213,128.94-.73*draft),(11.142,23.166,128.7-.688*draft),
          (10.54,24.314,129.144-.62*draft)],
         [.172,.423,.61,.698,.493,.013],ink,X,.713)
    curl([(6.341,16.81,136.437),(7.137,18.671,131.343),(6.118,20.121,126.31),
          (4.22,21.972,122.437),(2.864,21.654,120.37-draft),
          (2.823,20.46,118.777-draft),(4.567,18.402,118.207-draft)],
         [.36,2.053,2.683,1.944,1.327,.767,.02],o.hair,X,.541,.138)
    curl([(3.347,17.917,132.112),(3.664,19.163,126.77),(2.206,19.898,123.117),
          (1.026,21.667,120.638),(.851,22.513,119.471+.914*draft),
          (1.771,23.39,118.809+1.045*draft)],
         [.11,.457,.536,.318,.191,.013],ink,X,.746)
    # Separate the short, dark edge of the bangs from the lighter
    # quiff at the temples. Neither strand crosses a moving eyebrow.
    m.set('Locks')
    curl([(13.627,-5.042,144.1),(15.472,-5.584,141.513),(16.54,-5.822,138.77),
          (17.014,-6.037,135.957),(18.717,-5.617,134.784+draft),
          (19.396,-3.912,134.067+1.18*draft)],
         [.146,1.029,1.161,.91,.465,.021],o.hair,X,.581,.074)
    curl([(15.61,-4.377,140.01),(16.372,-4.511,137.41),(17.016,-4.623,134.87),
          (18.497,-4.269,133.248+.716*draft),(17.557,-2.372,130.933+.946*draft)],
         [.11,.631,.716,.421,.013],ink,X,.59)
