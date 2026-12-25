--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

with uTUI.Extents;
with uTUI.Points;
with uTUI.Vectors;

package body uTUI.Rectangles is

   ---------------
   -- Construct --
   ---------------

   function Construct
     (Origin : uTUI.Points.Point;
      Extent : uTUI.Extents.Extent) return Rectangle is
   begin
      if uTUI.Extents.Is_Empty (Extent) then
         return (0, 0, 0, 0);

      else
         return
           (Top    => Origin.Row,
            Bottom => Origin.Row + Extent.Rows,
            Left   => Origin.Column,
            Right  => Origin.Column + Extent.Columns);
      end if;
   end Construct;

   --------------
   -- Contains --
   --------------

   function Contains
     (Self  : Rectangle;
      Point : uTUI.Points.Point) return Boolean is
   begin
      return
        Point.Row >= Self.Top and Point.Row < Self.Bottom
        and Point.Column >= Self.Left and Point.Column < Self.Right;
   end Contains;

   ---------------
   -- Intersect --
   ---------------

   procedure Intersect
     (A : in out Rectangle;
      B : Rectangle) is
   begin
      A := Intersection (A, B);
   end Intersect;

   ------------------
   -- Intersection --
   ------------------

   function Intersection
     (A : Rectangle;
      B : Rectangle) return Rectangle
   is
      Top    : constant Row_Coordinate := Row_Coordinate'Max (A.Top, B.Top);
      Bottom : constant Row_Coordinate :=
        Row_Coordinate'Min (A.Bottom, B.Bottom);
      Left   : constant Column_Coordinate :=
        Column_Coordinate'Max (A.Left, B.Left);
      Right  : constant Column_Coordinate :=
        Column_Coordinate'Min (A.Right, B.Right);

   begin
      if Top >= Bottom or else Left >= Right then
         return (others => <>);

      else
         return (Top => Top, Right => Right, Bottom => Bottom, Left => Left);
      end if;
   end Intersection;

   --------------
   -- Is_Empty --
   --------------

   function Is_Empty (Self : Rectangle) return Boolean is
   begin
      return Self.Top >= Self.Bottom or Self.Left >= Self.Right;
   end Is_Empty;

   ---------------
   -- Translate --
   ---------------

   procedure Translate
     (Self   : in out Rectangle;
      Vector : uTUI.Vectors.Vector) is
   begin
      Self.Top    := Self.Top    + Vector.Rows;
      Self.Bottom := Self.Bottom + Vector.Rows;
      Self.Left   := Self.Left   + Vector.Columns;
      Self.Right  := Self.Right  + Vector.Columns;
   end Translate;

   -----------
   -- Union --
   -----------

   procedure Union
     (A : in out Rectangle;
      B : Rectangle) is
   begin
      if Is_Empty (A) then
         A := B;

      elsif not Is_Empty (B) then
         A.Top    := Row_Coordinate'Min (A.Top, B.Top);
         A.Bottom := Row_Coordinate'Max (A.Bottom, B.Bottom);
         A.Left   := Column_Coordinate'Min (A.Left, B.Left);
         A.Right  := Column_Coordinate'Max (A.Right, B.Right);
      end if;
   end Union;

end uTUI.Rectangles;
