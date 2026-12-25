--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Rectangle type representing a rectangular area with `Top`, `Right`,
--  `Bottom`, and `Left` coordinates. Each axis is specified as a half-open
--  interval `[Left, Right)` and `[Top, Bottom)`.

pragma Restrictions (No_Elaboration_Code);

limited with uTUI.Extents;
limited with uTUI.Points;
limited with uTUI.Vectors;

package uTUI.Rectangles
  with Pure
is

   type Rectangle is record
      Top    : Row_Coordinate    := 0;
      Right  : Column_Coordinate := 0;
      Bottom : Row_Coordinate    := 0;
      Left   : Column_Coordinate := 0;
   end record
     with Dynamic_Predicate =>
       Rectangle.Top <= Rectangle.Bottom
       and then Rectangle.Left <= Rectangle.Right;

   function Is_Empty (Self : Rectangle) return Boolean;

   function Construct
     (Origin : uTUI.Points.Point;
      Extent : uTUI.Extents.Extent) return Rectangle;
   --  Constructs a rectangle from the given origin point and extent.

   function Contains
     (Self  : Rectangle;
      Point : uTUI.Points.Point) return Boolean;

   procedure Translate
     (Self   : in out Rectangle;
      Vector : uTUI.Vectors.Vector);

   procedure Intersect
     (A : in out Rectangle;
      B : Rectangle);

   procedure Union
     (A : in out Rectangle;
      B : Rectangle);

   function Intersection
     (A : Rectangle;
      B : Rectangle) return Rectangle;

end uTUI.Rectangles;
