--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Interface for drawing operations
--
--  TODO: Text drawing should be refactored out into Text_Layouts.

with uTUI.Cell_Buffers;
with uTUI.Points;
with uTUI.Rectangles;
with uTUI.Strings;
with uTUI.Styles;

package uTUI.Canvases
  with Pure
is

   type Canvas (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer)
     is tagged limited private;

   not overriding procedure Set_Drawing_Area
     (Self : in out Canvas; Area : uTUI.Rectangles.Rectangle);
   --  Restrict drawing to Area in screen coordinates.

   not overriding procedure Fill
     (Self  : in out Canvas;
      Area  : uTUI.Rectangles.Rectangle;
      Style : uTUI.Styles.Style);

   not overriding procedure Start_Text
     (Self     : in out Canvas;
      Position : uTUI.Points.Point;
      Style    : uTUI.Styles.Style);

   not overriding procedure Put
     (Self      : in out Canvas;
      Character : uTUI.Code_Point);

   not overriding procedure Put
     (Self : in out Canvas;
      Text : uTUI.Strings.String_Literal_View);

private

   type Canvas (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer)
     is tagged limited
   record
      Drawing_Area  : uTUI.Rectangles.Rectangle;
      Text_Position : uTUI.Points.Point;
      Text_Style    : uTUI.Styles.Style;
   end record;

end uTUI.Canvases;
